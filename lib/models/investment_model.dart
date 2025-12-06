import 'package:cloud_firestore/cloud_firestore.dart';

enum InvestmentStatus { pending, completed, refunded, failed }

enum PaymentMethod { mtnMoney, moovMoney, orangeMoney, wave }

class InvestmentModel {
  final String id;
  final String investorId;
  final String projectId;
  final double amount;
  final PaymentMethod paymentMethod;
  final String? transactionId;
  final InvestmentStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;

  InvestmentModel({
    required this.id,
    required this.investorId,
    required this.projectId,
    required this.amount,
    required this.paymentMethod,
    this.transactionId,
    this.status = InvestmentStatus.pending,
    required this.createdAt,
    this.completedAt,
  });

  // Vérifier si l'investissement est complété
  bool get isCompleted => status == InvestmentStatus.completed;

  // Vérifier si l'investissement est en attente
  bool get isPending => status == InvestmentStatus.pending;

  // Convertir depuis Firestore
  factory InvestmentModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return InvestmentModel(
      id: doc.id,
      investorId: data['investorId'] ?? '',
      projectId: data['projectId'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.toString() == 'PaymentMethod.${data['paymentMethod']}',
        orElse: () => PaymentMethod.mtnMoney,
      ),
      transactionId: data['transactionId'],
      status: InvestmentStatus.values.firstWhere(
        (e) => e.toString() == 'InvestmentStatus.${data['status']}',
        orElse: () => InvestmentStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Convertir vers Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'investorId': investorId,
      'projectId': projectId,
      'amount': amount,
      'paymentMethod': paymentMethod.toString().split('.').last,
      'transactionId': transactionId,
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
    };
  }

  // Copier avec modifications
  InvestmentModel copyWith({
    String? id,
    String? investorId,
    String? projectId,
    double? amount,
    PaymentMethod? paymentMethod,
    String? transactionId,
    InvestmentStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return InvestmentModel(
      id: id ?? this.id,
      investorId: investorId ?? this.investorId,
      projectId: projectId ?? this.projectId,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionId: transactionId ?? this.transactionId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
