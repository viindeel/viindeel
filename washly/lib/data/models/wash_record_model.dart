import '../../domain/entities/wash_record_entity.dart';

class WashRecordModel extends WashRecordEntity {
  const WashRecordModel({
    super.id,
    required super.date,
    super.notes,
    super.weatherCondition,
    required super.createdAt,
  });

  factory WashRecordModel.fromMap(Map<String, dynamic> map) {
    return WashRecordModel(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      notes: map['notes'] as String?,
      weatherCondition: map['weather_condition'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'date': date.toIso8601String(),
      'notes': notes,
      'weather_condition': weatherCondition,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory WashRecordModel.fromEntity(WashRecordEntity entity) {
    return WashRecordModel(
      id: entity.id,
      date: entity.date,
      notes: entity.notes,
      weatherCondition: entity.weatherCondition,
      createdAt: entity.createdAt,
    );
  }
}
