import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'nourish_database.dart';

final nourishDatabaseProvider = Provider<NourishDatabase>((ref) {
  final database = NourishDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});
