import '../models/scan_record.dart';

class ScanService {
  final List<ScanRecord> _records = [];

  void save(ScanRecord record) {
    _records.add(record);
  }

  List<ScanRecord> getAll() {
    return List.unmodifiable(_records);
  }

  int totalRecords() {
    return _records.length;
  }

  void clear() {
    _records.clear();
  }
}