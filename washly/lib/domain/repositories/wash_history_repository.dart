import '../entities/wash_record_entity.dart';

abstract class WashHistoryRepository {
  Future<List<WashRecordEntity>> getAllRecords();
  Future<WashRecordEntity> addRecord(WashRecordEntity record);
  Future<void> deleteRecord(int id);
  Future<WashRecordEntity?> getLastRecord();
  Future<List<WashRecordEntity>> getRecordsByMonth(int year, int month);
}
