class Payment {
  final int id;
  final String referenceNumber;
  final double amount;
  final String paymentMethod;
  final String paymentType;
  final String status;
  final String? transactionId;
  final String? paidDate;

  Payment({
    required this.id,
    required this.referenceNumber,
    required this.amount,
    required this.paymentMethod,
    required this.paymentType,
    required this.status,
    this.transactionId,
    this.paidDate,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      referenceNumber: json['reference_number'],
      amount: json['amount'].toDouble(),
      paymentMethod: json['payment_method'],
      paymentType: json['payment_type'],
      status: json['status'],
      transactionId: json['transaction_id'],
      paidDate: json['paid_date'],
    );
  }
}