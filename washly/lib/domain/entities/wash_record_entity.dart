/// Represents a recorded car wash event
class WashRecordEntity {
  final int? id;
  final DateTime date;
  final String? notes;
  final String? weatherCondition;
  final DateTime createdAt;

  const WashRecordEntity({
    this.id,
    required this.date,
    this.notes,
    this.weatherCondition,
    required this.createdAt,
  });

  WashRecordEntity copyWith({
    int? id,
    DateTime? date,
    String? notes,
    String? weatherCondition,
    DateTime? createdAt,
  }) {
    return WashRecordEntity(
      id: id ?? this.id,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      weatherCondition: weatherCondition ?? this.weatherCondition,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
