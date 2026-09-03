/// SellTrack V5 - Store Health
/// Phase 2A: CDS Store Health data model
class StoreHealthData {
  final String storeCode;
  final String storeName;
  final String pgCode;
  final double openingValue;
  final double receivedValue;
  final double sellOutValue;
  final double actualClosingValue;
  final double stockDay;
  final String healthStatus;

  const StoreHealthData({
    required this.storeCode,
    required this.storeName,
    required this.pgCode,
    required this.openingValue,
    required this.receivedValue,
    required this.sellOutValue,
    required this.actualClosingValue,
    required this.stockDay,
    required this.healthStatus,
  });
}
