import 'dart:typed_data';

import 'package:hive_flutter/hive_flutter.dart';

/// Hive-backed local database. Values are stored as plain maps (no codegen),
/// so they can later be replaced by REST payloads.
class LocalDb {
  LocalDb._(
    this.users,
    this.passwords,
    this.session,
    this.reports,
    this.alerts,
    this.prefs,
  );

  final Box<dynamic> users;
  final Box<dynamic> passwords;
  final Box<dynamic> session;
  final Box<dynamic> reports;
  final Box<dynamic> alerts;
  final Box<dynamic> prefs;

  /// Opens all boxes. In tests pass [path] (real files) or [inMemory].
  static Future<LocalDb> open({String? path, bool inMemory = false}) async {
    if (inMemory) {
      await Hive.close(); // fresh, isolated boxes
      Hive.init('.');
    } else if (path == null) {
      await Hive.initFlutter();
    } else {
      Hive.init(path);
    }
    Future<Box<dynamic>> box(String n) =>
        Hive.openBox(n, bytes: inMemory ? Uint8List(0) : null);
    return LocalDb._(
      await box('users'),
      await box('passwords'),
      await box('session'),
      await box('reports'),
      await box('alerts'),
      await box('prefs'),
    );
  }

  Future<void> close() => Hive.close();
}

/// Decodes every value with [decode]; corrupt records are skipped, never thrown.
List<T> decodeAll<T>(
  Iterable<dynamic> values,
  T Function(Map<dynamic, dynamic>) decode,
) {
  final out = <T>[];
  for (final v in values) {
    try {
      if (v is Map) out.add(decode(v));
    } catch (_) {
      // Skip malformed record.
    }
  }
  return out;
}
