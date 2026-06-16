class PaymentModel {
  final String paymentId;
  final String bookingId;
  final String studentId;
  final String tutorId;
  final double amount;
  final String status; // 'success', 'pending', 'failed'
  final String paymentMethod;
  final DateTime timestamp;

  PaymentModel({
    required this.paymentId,
    required this.bookingId,
    required this.studentId,
    required this.tutorId,
    required this.amount,
    required this.status,
    required this.paymentMethod,
    required this.timestamp,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> map, String id) {
    return PaymentModel(
      paymentId: id,
      bookingId: map['bookingId'] ?? '',
      studentId: map['studentId'] ?? '',
      tutorId: map['tutorId'] ?? '',
      amount: map['amount'] != null ? (map['amount'] as num).toDouble() : 0.0,
      status: map['status'] ?? 'pending',
      paymentMethod: map['paymentMethod'] ?? 'Card',
      timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'studentId': studentId,
      'tutorId': tutorId,
      'amount': amount,
      'status': status,
      'paymentMethod': paymentMethod,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
