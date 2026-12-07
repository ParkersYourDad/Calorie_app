import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'secure_key_value_store.dart';

class PendingOperation {
  const PendingOperation({
    required this.id,
    required this.ownerId,
    required this.payload,
    required this.createdAt,
    this.attemptCount = 0,
    this.nextAttemptAt,
  });

  final String id;
  final String ownerId;
  final Map<String, Object?> payload;
  final DateTime createdAt;
  final int attemptCount;
  final DateTime? nextAttemptAt;

  PendingOperation copyWith({
    int? attemptCount,
    DateTime? nextAttemptAt,
  }) {
    return PendingOperation(
      id: id,
      ownerId: ownerId,
      payload: payload,
      createdAt: createdAt,
      attemptCount: attemptCount ?? this.attemptCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'payload': payload,
      'createdAtMicros': createdAt.toUtc().microsecondsSinceEpoch,
      'attemptCount': attemptCount,
      'nextAttemptAtMicros': nextAttemptAt?.toUtc().microsecondsSinceEpoch,
    };
  }

  factory PendingOperation.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final ownerId = json['ownerId'];
    final payload = json['payload'];
    final createdAtMicros = json['createdAtMicros'];
    final attemptCount = json['attemptCount'];
    final nextAttemptAtMicros = json['nextAttemptAtMicros'];

    if (id is! String ||
        ownerId is! String ||
        payload is! Map<String, dynamic> ||
        createdAtMicros is! int ||
        attemptCount is! int ||
        (nextAttemptAtMicros != null && nextAttemptAtMicros is! int)) {
      throw const FormatException('Invalid offline operation record.');
    }

    return PendingOperation(
      id: id,
      ownerId: ownerId,
      payload: Map<String, Object?>.from(payload),
      createdAt: DateTime.fromMicrosecondsSinceEpoch(
        createdAtMicros,
        isUtc: true,
      ),
      attemptCount: attemptCount,
      nextAttemptAt: nextAttemptAtMicros == null
          ? null
          : DateTime.fromMicrosecondsSinceEpoch(
              nextAttemptAtMicros as int,
              isUtc: true,
            ),
    );
  }
}

/// A small encrypted, durable queue for operations waiting to sync.
///
/// The whole queue envelope is authenticated and encrypted with AES-256-GCM.
/// The encryption key lives in platform secure storage; only the encrypted
/// envelope is written to the app-support directory.
class LocalOperationQueue {
  LocalOperationQueue({
    required SecureKeyValueStore secureKeyStore,
    Future<Directory> Function()? directoryProvider,
    this.fileName = 'nourish_offline_queue.enc',
  })  : _secureKeyStore = secureKeyStore,
        _directoryProvider =
            directoryProvider ?? getApplicationSupportDirectory;

  static const String _encryptionKeyName =
      'nourish.offline_queue.encryption_key';
  static const int _formatVersion = 1;

  final SecureKeyValueStore _secureKeyStore;
  final Future<Directory> Function() _directoryProvider;
  final String fileName;
  final AesGcm _cipher = AesGcm.with256bits();
  final Uuid _uuid = Uuid();

  Future<SecretKey>? _keyFuture;
  Future<void> _tail = Future<void>.value();

  Future<String> enqueue({
    required String ownerId,
    required Map<String, Object?> payload,
    String? idempotencyKey,
  }) {
    _validateOwnerId(ownerId);
    return _exclusive(() async {
      final operations = await _readAll();
      final id = idempotencyKey ?? _uuid.v4();

      final existingIndex =
          operations.indexWhere((operation) => operation.id == id);
      if (existingIndex != -1) {
        if (operations[existingIndex].ownerId != ownerId) {
          throw StateError('Idempotency key is already used by another owner.');
        }
        return id;
      }

      operations.add(
        PendingOperation(
          id: id,
          ownerId: ownerId,
          payload: payload,
          createdAt: DateTime.now().toUtc(),
        ),
      );
      await _writeAll(operations);
      return id;
    });
  }

  Future<List<PendingOperation>> pending({
    required String ownerId,
    DateTime? now,
    int limit = 50,
  }) {
    _validateOwnerId(ownerId);
    return _exclusive(() async {
      if (limit <= 0) return <PendingOperation>[];

      final currentTime = (now ?? DateTime.now()).toUtc();
      final operations = await _readAll();
      operations.sort(
        (left, right) => left.createdAt.compareTo(right.createdAt),
      );

      return operations
          .where(
            (operation) =>
                operation.ownerId == ownerId &&
                (operation.nextAttemptAt == null ||
                    !operation.nextAttemptAt!.isAfter(currentTime)),
          )
          .take(limit)
          .toList(growable: false);
    });
  }

  Future<int> queuedCount({required String ownerId}) {
    _validateOwnerId(ownerId);
    return _exclusive(() async {
      final operations = await _readAll();
      return operations
          .where((operation) => operation.ownerId == ownerId)
          .length;
    });
  }

  Future<void> markSynced(String id, {required String ownerId}) {
    _validateOwnerId(ownerId);
    return _exclusive(() async {
      final operations = await _readAll();
      final originalLength = operations.length;
      operations.removeWhere(
        (operation) => operation.id == id && operation.ownerId == ownerId,
      );
      if (operations.length == originalLength) return;
      await _writeAll(operations);
    });
  }

  Future<void> scheduleRetry(
    String id, {
    required String ownerId,
    required DateTime retryAt,
  }) {
    _validateOwnerId(ownerId);
    return _exclusive(() async {
      final operations = await _readAll();
      final index = operations.indexWhere(
        (operation) => operation.id == id && operation.ownerId == ownerId,
      );
      if (index == -1) {
        throw StateError('Offline operation not found: $id');
      }

      operations[index] = operations[index].copyWith(
        attemptCount: operations[index].attemptCount + 1,
        nextAttemptAt: retryAt.toUtc(),
      );
      await _writeAll(operations);
    });
  }

  Future<void> clearForOwner(String ownerId) {
    _validateOwnerId(ownerId);
    return _exclusive(() async {
      final operations = await _readAll();
      operations.removeWhere((operation) => operation.ownerId == ownerId);
      await _writeAll(operations);
    });
  }

  Future<List<PendingOperation>> _readAll() async {
    final file = await _queueFile();
    if (!await file.exists()) return <PendingOperation>[];

    final key = await _encryptionKey(file);
    final envelope = _decodeObject(await file.readAsString());
    if (envelope['version'] != _formatVersion) {
      throw const FormatException('Unsupported offline queue version.');
    }

    final secretBox = SecretBox(
      _decodeBytes(envelope, 'ciphertext'),
      nonce: _decodeBytes(envelope, 'nonce'),
      mac: Mac(_decodeBytes(envelope, 'mac')),
    );
    final clearBytes = await _cipher.decrypt(secretBox, secretKey: key);
    final decoded = jsonDecode(utf8.decode(clearBytes));

    if (decoded is! List<dynamic>) {
      throw const FormatException('Invalid offline queue payload.');
    }

    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid offline queue item.');
      }
      return PendingOperation.fromJson(item);
    }).toList(growable: true);
  }

  Future<void> _writeAll(List<PendingOperation> operations) async {
    final directory = await _directoryProvider();
    await directory.create(recursive: true);
    final file = File('${directory.path}/$fileName');
    final key = await _encryptionKey(file);
    final clearBytes = utf8.encode(
      jsonEncode(operations.map((operation) => operation.toJson()).toList()),
    );
    final secretBox = await _cipher.encrypt(clearBytes, secretKey: key);
    final envelope = jsonEncode({
      'version': _formatVersion,
      'nonce': base64UrlEncode(secretBox.nonce),
      'ciphertext': base64UrlEncode(secretBox.cipherText),
      'mac': base64UrlEncode(secretBox.mac.bytes),
    });

    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(envelope, flush: true);
    await temporaryFile.rename(file.path);
  }

  Future<SecretKey> _encryptionKey(File file) {
    return _keyFuture ??= _loadOrCreateKey(file);
  }

  Future<SecretKey> _loadOrCreateKey(File file) async {
    final storedKey = await _secureKeyStore.read(_encryptionKeyName);
    if (storedKey != null) {
      final keyBytes = base64Url.decode(storedKey);
      if (keyBytes.length != 32) {
        throw const FormatException('Invalid offline queue encryption key.');
      }
      return SecretKey(keyBytes);
    }

    if (await file.exists()) {
      throw StateError(
        'Offline queue key is missing. Refusing to overwrite encrypted data.',
      );
    }

    final keyBytes = List<int>.generate(
      32,
      (_) => Random.secure().nextInt(256),
      growable: false,
    );
    await _secureKeyStore.write(
      _encryptionKeyName,
      base64UrlEncode(keyBytes),
    );
    return SecretKey(keyBytes);
  }

  void _validateOwnerId(String ownerId) {
    if (ownerId.trim().isEmpty) {
      throw ArgumentError.value(ownerId, 'ownerId', 'must not be empty');
    }
  }

  Future<File> _queueFile() async {
    final directory = await _directoryProvider();
    return File('${directory.path}/$fileName');
  }

  Map<String, dynamic> _decodeObject(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid offline queue envelope.');
    }
    return decoded;
  }

  List<int> _decodeBytes(Map<String, dynamic> envelope, String key) {
    final value = envelope[key];
    if (value is! String) {
      throw FormatException('Missing offline queue field: $key');
    }
    return base64Url.decode(value);
  }

  Future<T> _exclusive<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    final previous = _tail;
    _tail = completer.future.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return previous.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
      return completer.future;
    });
  }
}
