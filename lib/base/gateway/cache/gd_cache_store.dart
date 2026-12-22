import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

import '../database/daos/cache_items_dao.dart';
import '../database/gd_database.dart';

// Last API response per key over cache_items, with a TTL; a feature's local datasource wraps it.
final class GDCacheStore {
  GDCacheStore(this._dao, this._now);

  final CacheItemsDao _dao;
  final DateTime Function() _now;

  static final _log = Logger('Cache');

  // Null when the key was never written or its entry cannot be read back; an expired entry still comes back, marked stale.
  Future<GDCacheEntry<T>?> read<T>(String key, T Function(Object json) decode) async {
    try {
      return await _find(key, decode);
    } on _UnreadableEntryException {
      // Read again under the write lock, so a fresh entry written meanwhile is returned instead of dropped.
      return _dao.attachedDatabase.writeTransaction(() => _findOrDrop(key, decode));
    }
  }

  // The TTL keeps whole seconds and must be at least one second.
  Future<void> write(String key, Object json, Duration ttl) async {
    if (ttl < const Duration(seconds: 1)) throw ArgumentError.value(ttl, 'ttl', 'must be at least one second');
    await _dao.write(key: key, json: json, fetchedAt: _now.call(), ttl: ttl);
  }

  Future<bool> remove(String key) => _dao.remove(key);

  Future<GDCacheEntry<T>?> _find<T>(String key, T Function(Object json) decode) async {
    final CacheItemRow? row;
    try {
      row = await _dao.find(key);
    } on FormatException catch (error) {
      throw _UnreadableEntryException(error.runtimeType);
    }
    if (row == null) return null;

    final T value;
    try {
      value = decode.call(row.json);
    } on Object catch (error) {
      throw _UnreadableEntryException(error.runtimeType);
    }

    // A fetch time ahead of now means the clock went back, so the age is unknown.
    final now = _now.call();
    final isStale = now.isBefore(row.fetchedAt) || !now.isBefore(row.fetchedAt.add(row.ttl));
    return GDCacheEntry(value, row.fetchedAt, isStale: isStale);
  }

  Future<GDCacheEntry<T>?> _findOrDrop<T>(String key, T Function(Object json) decode) async {
    try {
      return await _find(key, decode);
    } on _UnreadableEntryException catch (exception) {
      _log.warning('Dropped unreadable cache entry $key (${exception.errorType})');
      await _dao.remove(key);
      return null;
    }
  }
}

@immutable
final class GDCacheEntry<T> with Equatable {
  const GDCacheEntry(this.value, this.fetchedAt, {required this.isStale});

  final T value;
  final DateTime fetchedAt;
  final bool isStale;

  @override
  List<Object?> get props => [value, fetchedAt, isStale];
}

// Holds the error type only: a FormatException message quotes the stored JSON.
final class _UnreadableEntryException implements Exception {
  const _UnreadableEntryException(this.errorType);

  final Type errorType;
}
