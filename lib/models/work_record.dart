class WorkRecord {
  final int? id;
  final String date; // yyyy-MM-dd
  final double? amount; // 模式1: 直接金额
  final double? unitPrice; // 模式2: 单价
  final double? quantity; // 模式2: 数量
  final double finalAmount; // 最终金额（用于统计）
  final String note;
  final String createdAt; // ISO 时间戳

  WorkRecord({
    this.id,
    required this.date,
    this.amount,
    this.unitPrice,
    this.quantity,
    required this.finalAmount,
    this.note = '',
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  /// 是否为"单价×数量"模式
  bool get isUnitPriceMode => unitPrice != null && quantity != null;

  /// 输入模式描述
  String get inputModeLabel =>
      isUnitPriceMode ? '单价×数量' : '直接金额';

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'date': date,
      'amount': amount,
      'unit_price': unitPrice,
      'quantity': quantity,
      'final_amount': finalAmount,
      'note': note,
      'created_at': createdAt,
    };
  }

  factory WorkRecord.fromMap(Map<String, dynamic> map) {
    return WorkRecord(
      id: map['id'] as int?,
      date: map['date'] as String,
      amount: (map['amount'] as num?)?.toDouble(),
      unitPrice: (map['unit_price'] as num?)?.toDouble(),
      quantity: (map['quantity'] as num?)?.toDouble(),
      finalAmount: (map['final_amount'] as num).toDouble(),
      note: map['note'] as String? ?? '',
      createdAt: map['created_at'] as String?,
    );
  }

  WorkRecord copyWith({
    int? id,
    String? date,
    double? amount,
    double? unitPrice,
    double? quantity,
    double? finalAmount,
    String? note,
    String? createdAt,
  }) {
    return WorkRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      finalAmount: finalAmount ?? this.finalAmount,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
