import '../../domain/entities/wash_record_entity.dart';
import '../../domain/repositories/wash_history_repository.dart';
import '../datasources/wash_history_local_datasource.dart';
import '../models/wash_record_model.dart';

class WashHistoryRepositoryImpl implements WashHistoryRepository {
  final WashHistoryLocalDatasource _datasource;

  WashHistoryRepositoryImpl(this._datasource);

  @override
  Future<List<WashRecordEntity>> getAllRecords() async {
    return _datasource.getAllRecords();
  }

  @override
  Future<WashRecordEntity> addRecord(WashRecordEntity record) async {
    final model = WashRecordModel.fromEntity(record);
    return _datasource.insertRecord(model);
  }

  @override
  Future<void> deleteRecord(int id) async {
    return _datasource.deleteRecord(id);
  }

  @override
  Future<WashRecordEntity?> getLastRecord() async {
    return _datasource.getLastRecord();
  }

  @override
  Future<List<WashRecordEntity>> getRecordsByMonth(int year, int month) async {
    return _datasource.getRecordsByMonth(year, month);
  }
}
