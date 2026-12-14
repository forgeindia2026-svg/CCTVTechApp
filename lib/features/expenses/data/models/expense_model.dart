import '../../domain/entities/expense_entity.dart';

class ExpenseModel extends ExpenseEntity {
  const ExpenseModel({
    required super.id,
    required super.technicianId,
    required super.technicianName,
    required super.expenseType,
    super.fundSource = '',
    super.paymentMode = 'Cash',
    super.referenceId = '',
    required super.date,
    super.time = '',
    required super.category,
    required super.amount,
    super.notes = '',
    super.receiptPhoto = '',
    super.jobCode = '',
    required super.status,
    super.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      technicianId: json['technicianId']?.toString() ?? '',
      technicianName: json['technicianName']?.toString() ?? json['employeeName']?.toString() ?? 'Technician',
      expenseType: json['expenseType']?.toString() ?? 'TECHNICIAN',
      fundSource: json['fundSource']?.toString() ?? '',
      paymentMode: json['paymentMode']?.toString() ?? 'Cash',
      referenceId: json['referenceId']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Miscellaneous',
      amount: (json['amount'] is num) ? (json['amount'] as num).toDouble() : (double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0),
      notes: json['notes']?.toString() ?? '',
      receiptPhoto: json['receiptPhoto']?.toString() ?? json['receiptUrl']?.toString() ?? '',
      jobCode: json['jobCode']?.toString() ?? '',
      status: json['status']?.toString() ?? 'PENDING',
      createdAt: json['createdAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) '_id': id,
      'technicianId': technicianId,
      'technicianName': technicianName,
      'expenseType': expenseType,
      'fundSource': fundSource,
      'paymentMode': paymentMode,
      'referenceId': referenceId,
      'date': date,
      'time': time,
      'category': category,
      'amount': amount,
      'notes': notes,
      'receiptPhoto': receiptPhoto,
      'jobCode': jobCode,
      'status': status,
    };
  }
}
