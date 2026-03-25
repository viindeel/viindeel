import 'package:flutter/foundation.dart';
import '../../domain/entities/wash_record_entity.dart';
import '../../domain/usecases/wash_history_usecase.dart';

class WashHistoryProvider extends ChangeNotifier {
  final WashHistoryUsecase _usecase;

  List<WashRecordEntity> _records = [];
  bool _isLoading = false;
  Map<String, dynamic> _stats = {};

  List<WashRecordEntity> get records => _records;
  bool get isLoading => _isLoading;
  Map<String, dynamic> get stats => _stats;

  WashHistoryProvider(this._usecase) {
    loadRecords();
  }

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();
    try {
      _records = await _usecase.getAllRecords();
      _stats = _usecase.calculateStats(_records);
    } catch (e) {
      debugPrint('Error loading wash records: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRecord({
    required DateTime date,
    String? notes,
    String? weatherCondition,
  }) async {
    try {
      await _usecase.addRecord(
        date: date,
        notes: notes,
        weatherCondition: weatherCondition,
      );
      await loadRecords();
    } catch (e) {
      debugPrint('Error adding wash record: $e');
    }
  }

  Future<void> deleteRecord(int id) async {
    try {
      await _usecase.deleteRecord(id);
      await loadRecords();
    } catch (e) {
      debugPrint('Error deleting wash record: $e');
    }
  }

  /// Check if a specific day has a wash record
  bool hasWashOnDay(DateTime day) {
    return _records.any((r) =>
        r.date.year == day.year &&
        r.date.month == day.month &&
        r.date.day == day.day);
  }
}
