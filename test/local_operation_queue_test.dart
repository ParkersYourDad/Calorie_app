import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nourish/core/storage/local_operation_queue.dart';
import 'package:nourish/core/storage/secure_key_value_store.dart';

void main() {
  late Directory temporaryDirectory;
  late _MemorySecureKeyValueStore secureKeyStore;
  late LocalOperationQueue queue;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'nourish-queue-',
    );
    secureKeyStore = _MemorySecureKeyValueStore();
    queue = LocalOperationQueue(
      secureKeyStore: secureKeyStore,
      directoryProvider: () async => temporaryDirectory,
    );
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('encrypts queued payloads and supports idempotent enqueue', () async {
    const payload = <String, Object?>{
      'type': 'food_log',
      'foodName': 'private meal name',
      'calories': 420,
    };

    final firstId = await queue.enqueue(
      ownerId: 'user-1',
      payload: payload,
      idempotencyKey: 'operation-1',
    );
    final duplicateId = await queue.enqueue(
      ownerId: 'user-1',
      payload: payload,
      idempotencyKey: 'operation-1',
    );

    expect(firstId, 'operation-1');
    expect(duplicateId, firstId);
    expect(await queue.queuedCount(ownerId: 'user-1'), 1);

    final file = File('${temporaryDirectory.path}/nourish_offline_queue.enc');
    final encryptedContents = await file.readAsString();
    expect(encryptedContents, isNot(contains('private meal name')));

    final pending = await queue.pending(ownerId: 'user-1');
    expect(pending, hasLength(1));
    expect(pending.single.payload['foodName'], 'private meal name');
    expect(pending.single.payload['calories'], 420);
    expect(await queue.pending(ownerId: 'user-2'), isEmpty);
    expect(await queue.queuedCount(ownerId: 'user-2'), 0);
  });

  test('delays retries and increments attempt count', () async {
    final id = await queue.enqueue(
      ownerId: 'user-1',
      payload: const {'type': 'activity_log'},
    );
    final now = DateTime.utc(2026, 12, 7, 10);
    final retryAt = now.add(const Duration(minutes: 30));

    await queue.scheduleRetry(id, ownerId: 'user-1', retryAt: retryAt);

    expect(await queue.pending(ownerId: 'user-1', now: now), isEmpty);

    final due = await queue.pending(ownerId: 'user-1', now: retryAt);
    expect(due, hasLength(1));
    expect(due.single.attemptCount, 1);
    expect(due.single.nextAttemptAt, retryAt);
  });

  test('removes an operation after successful sync', () async {
    final id = await queue.enqueue(
      ownerId: 'user-1',
      payload: const {'type': 'hydration_log'},
    );

    await queue.markSynced(id, ownerId: 'user-1');

    expect(await queue.queuedCount(ownerId: 'user-1'), 0);
    expect(await queue.pending(ownerId: 'user-1'), isEmpty);
  });

  test('refuses to overwrite encrypted data if the key is missing', () async {
    await queue.enqueue(
      ownerId: 'user-1',
      payload: const {'type': 'private_record'},
    );
    await secureKeyStore.delete('nourish.offline_queue.encryption_key');

    final reopenedQueue = LocalOperationQueue(
      secureKeyStore: secureKeyStore,
      directoryProvider: () async => temporaryDirectory,
    );

    await expectLater(
      reopenedQueue.pending(ownerId: 'user-1'),
      throwsA(isA<StateError>()),
    );
  });

  test(
    'rejects empty owners and cross-account idempotency collisions',
    () async {
      expect(
        () => queue.enqueue(ownerId: ' ', payload: const {}),
        throwsArgumentError,
      );

      await queue.enqueue(
        ownerId: 'user-1',
        payload: const {'type': 'food_log'},
        idempotencyKey: 'shared-id',
      );

      await expectLater(
        queue.enqueue(
          ownerId: 'user-2',
          payload: const {'type': 'food_log'},
          idempotencyKey: 'shared-id',
        ),
        throwsStateError,
      );
    },
  );

  test('clears only the selected account queue', () async {
    await queue.enqueue(ownerId: 'user-1', payload: const {'sequence': 1});
    await queue.enqueue(ownerId: 'user-2', payload: const {'sequence': 2});

    await queue.clearForOwner('user-1');

    expect(await queue.queuedCount(ownerId: 'user-1'), 0);
    expect(await queue.queuedCount(ownerId: 'user-2'), 1);
  });

  test('serializes concurrent enqueue operations', () async {
    final ids = await Future.wait(
      List.generate(
        12,
        (index) =>
            queue.enqueue(ownerId: 'user-1', payload: {'sequence': index}),
      ),
    );

    expect(ids.toSet(), hasLength(12));
    expect(await queue.queuedCount(ownerId: 'user-1'), 12);
  });
}

class _MemorySecureKeyValueStore implements SecureKeyValueStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }
}
