import '../entities/wash_record_entity.dart';
import '../repositories/wash_history_repository.dart';

class WashHistoryUsecase {
  final WashHistoryRepository _repository;

  WashHistoryUsecase(this._repository);

  Future<List<WashRecordEntity>> getAllRecords() => _repository.getAllRecords();

  Future<WashRecordEntity> addRecord({
    required DateTime date,
    String? notes,
    String? weatherCondition,
  }) {
    final record = WashRecordEntity(
      date: date,
      notes: notes,
      weatherCondition: weatherCondition,
      createdAt: DateTime.now(),
    );
    return _repository.addRecord(record);
  }

  Future<void> deleteRecord(int id) => _repository.deleteRecord(id);

  Future<WashRecordEntity?> getLastRecord() => _repository.getLastRecord();

  Future<List<WashRecordEntity>> getRecordsByMonth(int year, int month) =>
      _repository.getRecordsByMonth(year, month);

  /// Returns statistics about wash history
  Map<String, dynamic> calculateStats(List<WashRecordEntity> records) {
    if (records.isEmpty) {
      return {
        'totalWashes': 0,
        'washesThisMonth': 0,
        'lastWash': null,
        'avgDaysBetweenWashes': null,
      };
    }

    final now = DateTime.now();
    final washesThisMonth = records
        .where((r) => r.date.year == now.year && r.date.month == now.month)
        .length;

    final sorted = List<WashRecordEntity>.from(records)
      ..sort((a, b) => b.date.compareTo(a.date));
    final lastWash = sorted.first;

    double? avgDays;
    if (sorted.length >= 2) {
      int totalDays = 0;
      for (int i = 0; i < sorted.length - 1; i++) {
        totalDays += sorted[i].date.difference(sorted[i + 1].date).inDays.abs();
      }
      avgDays = totalDays / (sorted.length - 1);
    }

    return {
      'totalWashes': records.length,
      'washesThisMonth': washesThisMonth,
      'lastWash': lastWash,
      'avgDaysBetweenWashes': avgDays,
    };
  }
}
