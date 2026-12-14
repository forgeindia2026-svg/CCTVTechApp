import 'package:equatable/equatable.dart';

class ExpenseEntity extends Equatable {
  final String id;
  final String technicianId;
  final String technicianName;
  final String expenseType;
  final String fundSource;
  final String paymentMode;
  final String referenceId;
  final String date;
  final String time;
  final String category;
  final double amount;
  final String notes;
  final String receiptPhoto;
  final String jobCode;
  final String status;
  final String? createdAt;

  const ExpenseEntity({
    required this.id,
    required this.technicianId,
    required this.technicianName,
    required this.expenseType,
    this.fundSource = '',
    this.paymentMode = 'Cash',
    this.referenceId = '',
    required this.date,
    this.time = '',
    required this.category,
    required this.amount,
    this.notes = '',
    this.receiptPhoto = '',
    this.jobCode = '',
    required this.status,
    this.createdAt,
  });

  bool get isApproved => status.toUpperCase() == 'APPROVED';
  bool get isPending => status.toUpperCase() == 'PENDING';
  bool get isRejected => status.toUpperCase() == 'REJECTED';

  @override
  List<Object?> get props => [
        id,
        technicianId,
        technicianName,
        expenseType,
        fundSource,
        paymentMode,
        referenceId,
        date,
        time,
        category,
        amount,
        notes,
        receiptPhoto,
        jobCode,
        status,
        createdAt,
      ];
}
