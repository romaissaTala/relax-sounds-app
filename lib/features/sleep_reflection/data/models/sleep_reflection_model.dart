// lib/features/sleep_reflection/data/models/sleep_reflection_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/sleep_reflection.dart';

class SleepReflectionModel extends SleepReflection {
  const SleepReflectionModel({
    required super.id,
    required super.sessionId,
    required super.createdAt,
    required super.qualityRating,
    required super.mood,
    super.notes,
    super.actualSleepDuration,
    super.awakenings,
    super.factors,
  });

  factory SleepReflectionModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final ts = data['createdAt'] as Timestamp;
    final sleepMs = data['actualSleepDurationMs'] as int?;

    return SleepReflectionModel(
      id:                   doc.id,
      sessionId:            data['sessionId']    as String,
      createdAt:            ts.toDate(),
      qualityRating:        data['qualityRating'] as int,
      mood:                 data['mood']          as String,
      notes:                data['notes']         as String?,
      actualSleepDuration:  sleepMs != null
                              ? Duration(milliseconds: sleepMs)
                              : null,
      awakenings:           data['awakenings']   as int?,
      factors:              List<String>.from(data['factors'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'sessionId':             sessionId,
    'createdAt':             Timestamp.fromDate(createdAt),
    'qualityRating':         qualityRating,
    'mood':                  mood,
    'notes':                 notes,
    'actualSleepDurationMs': actualSleepDuration?.inMilliseconds,
    'awakenings':            awakenings,
    'factors':               factors,
  };

  factory SleepReflectionModel.fromJson(Map<String, dynamic> json) {
    return SleepReflectionModel(
      id:                   json['id'],
      sessionId:            json['sessionId'],
      createdAt:            DateTime.parse(json['createdAt']),
      qualityRating:        json['qualityRating'],
      mood:                 json['mood'],
      notes:                json['notes'],
      actualSleepDuration:  json['actualSleepDurationMs'] != null
                              ? Duration(milliseconds: json['actualSleepDurationMs'])
                              : null,
      awakenings:           json['awakenings'],
      factors:              List<String>.from(json['factors'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'id':                    id,
    'sessionId':             sessionId,
    'createdAt':             createdAt.toIso8601String(),
    'qualityRating':         qualityRating,
    'mood':                  mood,
    'notes':                 notes,
    'actualSleepDurationMs': actualSleepDuration?.inMilliseconds,
    'awakenings':            awakenings,
    'factors':               factors,
  };
}