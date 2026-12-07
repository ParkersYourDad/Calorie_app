import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'local_operation_queue.dart';
import 'secure_key_value_store.dart';

final localOperationQueueProvider = Provider<LocalOperationQueue>((ref) {
  return LocalOperationQueue(
    secureKeyStore: const FlutterSecureKeyValueStore(
      const FlutterSecureStorage(),
    ),
  );
});
