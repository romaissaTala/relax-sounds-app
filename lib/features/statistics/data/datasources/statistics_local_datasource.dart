import 'package:hive/hive.dart';

// Interface
abstract class StatisticsLocalDatasource {
  Future<void>   saveSession(Map<String, dynamic> session);
  Future<void>   updateSession(String id, Map<String, dynamic> data);
  List<Map<String, dynamic>> getAllSessions();
  Map<String, dynamic>? getActiveSession();
  Future<void>   clearActiveSession();
}

// Implementation using Hive
class StatisticsLocalDatasourceImpl implements StatisticsLocalDatasource {
  final Box _sessionsBox;
  static const String _activeSessionKey = '__active_session__';

  StatisticsLocalDatasourceImpl({required Box sessionsBox})
      : _sessionsBox = sessionsBox;

  @override
  Future<void> saveSession(Map<String, dynamic> session) async {
    await _sessionsBox.put(session['id'], session);
  }

  @override
  Future<void> updateSession(String id, Map<String, dynamic> data) async {
    final existing = _sessionsBox.get(id);
    if (existing != null) {
      final updated = Map<String, dynamic>.from(existing as Map)..addAll(data);
      await _sessionsBox.put(id, updated);
    }
  }

  @override
  List<Map<String, dynamic>> getAllSessions() {
    return _sessionsBox.values
        .whereType<Map>()
        .where((m) => m['id'] != _activeSessionKey)
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  @override
  Map<String, dynamic>? getActiveSession() {
    final raw = _sessionsBox.get(_activeSessionKey);
    if (raw == null) return null;
    return Map<String, dynamic>.from(raw as Map);
  }

  @override
  Future<void> clearActiveSession() async {
    await _sessionsBox.delete(_activeSessionKey);
  }
}