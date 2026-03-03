// lib/features/statistics/data/models/sleep_session_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/sleep_session.dart';

class SleepSessionModel extends SleepSession {
  const SleepSessionModel({
    required super.id,
    required super.startTime,
    required super.soundId,
    required super.soundName,
    required super.soundCategory,
    super.endTime,
    super.duration,
    super.quality,
    super.notes,
    super.wasInterrupted,
  });

  // ── From Firestore ─────────────────────────────────────────
  factory SleepSessionModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final startTs = data['startTime'] as Timestamp;
    final endTs   = data['endTime']   as Timestamp?;
    final durationMs = data['durationMs'] as int? ?? 0;

    return SleepSessionModel(
      id:            doc.id,
      startTime:     startTs.toDate(),
      endTime:       endTs?.toDate(),
      duration:      Duration(milliseconds: durationMs),
      soundId:       data['soundId']       as String? ?? '',
      soundName:     data['soundName']     as String? ?? '',
      soundCategory: data['soundCategory'] as String? ?? '',
      quality:       data['quality']       as int?,
      notes:         data['notes']         as String?,
      wasInterrupted: data['wasInterrupted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'startTime':     Timestamp.fromDate(startTime),
    'endTime':       endTime != null ? Timestamp.fromDate(endTime!) : null,
    'durationMs':    duration.inMilliseconds,
    'soundId':       soundId,
    'soundName':     soundName,
    'soundCategory': soundCategory,
    'quality':       quality,
    'notes':         notes,
    'wasInterrupted': wasInterrupted,
  };

  // ── From / To Hive JSON ────────────────────────────────────
  factory SleepSessionModel.fromJson(Map<String, dynamic> json) {
    return SleepSessionModel(
      id:            json['id'],
      startTime:     DateTime.parse(json['startTime']),
      endTime:       json['endTime'] != null
                       ? DateTime.parse(json['endTime'])
                       : null,
      duration:      Duration(milliseconds: json['durationMs'] ?? 0),
      soundId:       json['soundId'],
      soundName:     json['soundName'],
      soundCategory: json['soundCategory'],
      quality:       json['quality'],
      notes:         json['notes'],
      wasInterrupted: json['wasInterrupted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':            id,
    'startTime':     startTime.toIso8601String(),
    'endTime':       endTime?.toIso8601String(),
    'durationMs':    duration.inMilliseconds,
    'soundId':       soundId,
    'soundName':     soundName,
    'soundCategory': soundCategory,
    'quality':       quality,
    'notes':         notes,
    'wasInterrupted': wasInterrupted,
  };
}