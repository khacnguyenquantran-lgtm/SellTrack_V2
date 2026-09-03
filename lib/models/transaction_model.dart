/// ------------------------------------------------------------
/// SellTrack
/// File: transaction_model.dart
/// Module: Model
/// Purpose: Sales Transaction Model
///
/// Report Status:
/// 0 = Chưa báo cáo
/// 1 = Đã báo cáo
///
/// Author: OpenAI + Mr Quân
/// Since: V1.0
/// ------------------------------------------------------------

import 'dart:convert';

class TransactionModel {
  final int? id;
  final String txnNo;
  final String txnDateTime;
  final String storeCode;
  final String? userCode;
  final String barcode;
  final String skuCode;
  final String productName;
  final String? brand;
  final String? category;
  final String? uom;
  final double unitPrice;
  final int qty;
  final double amount;
  final int syncStatus;
  final int reportStatus;
  final String? createdAt;
  final String? updatedAt;

  const TransactionModel({
    this.id,
    required this.txnNo,
    required this.txnDateTime,
    required this.storeCode,
    this.userCode,
    required this.barcode,
    required this.skuCode,
    required this.productName,
    this.brand,
    this.category,
    this.uom,
    required this.unitPrice,
    required this.qty,
    required this.amount,
    this.syncStatus = 0,
    this.reportStatus = 0,
    this.createdAt,
    this.updatedAt,
  });

  TransactionModel copyWith({
    int? id,
    String? txnNo,
    String? txnDateTime,
    String? storeCode,
    String? userCode,
    String? barcode,
    String? skuCode,
    String? productName,
    String? brand,
    String? category,
    String? uom,
    double? unitPrice,
    int? qty,
    double? amount,
    int? syncStatus,
    int? reportStatus,
    String? createdAt,
    String? updatedAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      txnNo: txnNo ?? this.txnNo,
      txnDateTime: txnDateTime ?? this.txnDateTime,
      storeCode: storeCode ?? this.storeCode,
      userCode: userCode ?? this.userCode,
      barcode: barcode ?? this.barcode,
      skuCode: skuCode ?? this.skuCode,
      productName: productName ?? this.productName,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      uom: uom ?? this.uom,
      unitPrice: unitPrice ?? this.unitPrice,
      qty: qty ?? this.qty,
      amount: amount ?? this.amount,
      syncStatus: syncStatus ?? this.syncStatus,
      reportStatus: reportStatus ?? this.reportStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'txn_no': txnNo,
      'txn_datetime': txnDateTime,
      'store_code': storeCode,
      'user_code': userCode,
      'barcode': barcode,
      'sku_code': skuCode,
      'product_name': productName,
      'brand': brand,
      'category': category,
      'uom': uom,
      'unit_price': unitPrice,
      'qty': qty,
      'amount': amount,
      'sync_status': syncStatus,
      'report_status': reportStatus,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory TransactionModel.fromMap(
    Map<String, dynamic> map,
  ) {
    return TransactionModel(
      id: map['id'] as int?,
      txnNo: map['txn_no'] ?? '',
      txnDateTime: map['txn_datetime'] ?? '',
      storeCode: map['store_code'] ?? '',
      userCode: map['user_code'],
      barcode: map['barcode'] ?? '',
      skuCode: map['sku_code'] ?? '',
      productName: map['product_name'] ?? '',
      brand: map['brand'],
      category: map['category'],
      uom: map['uom'],
      unitPrice: (map['unit_price'] as num).toDouble(),
      qty: map['qty'] as int,
      amount: (map['amount'] as num).toDouble(),
      syncStatus: map['sync_status'] ?? 0,
      reportStatus: map['report_status'] ?? 0,
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  String toJson() => jsonEncode(toMap());

  factory TransactionModel.fromJson(String source) =>
      TransactionModel.fromMap(jsonDecode(source));

  @override
  String toString() {
    return 'TransactionModel('
        'id: $id, '
        'txnNo: $txnNo, '
        'barcode: $barcode, '
        'qty: $qty, '
        'amount: $amount, '
        'reportStatus: $reportStatus'
        ')';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is TransactionModel &&
        other.id == id &&
        other.txnNo == txnNo &&
        other.txnDateTime == txnDateTime &&
        other.storeCode == storeCode &&
        other.userCode == userCode &&
        other.barcode == barcode &&
        other.skuCode == skuCode &&
        other.productName == productName &&
        other.brand == brand &&
        other.category == category &&
        other.uom == uom &&
        other.unitPrice == unitPrice &&
        other.qty == qty &&
        other.amount == amount &&
        other.syncStatus == syncStatus &&
        other.reportStatus == reportStatus &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      txnNo,
      txnDateTime,
      storeCode,
      userCode,
      barcode,
      skuCode,
      productName,
      brand,
      category,
      uom,
      unitPrice,
      qty,
      amount,
      syncStatus,
      reportStatus,
      createdAt,
      updatedAt,
    );
  }
}