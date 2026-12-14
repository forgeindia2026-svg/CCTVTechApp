import 'package:equatable/equatable.dart';

abstract class ExpensesEvent extends Equatable {
  const ExpensesEvent();

  @override
  List<Object?> get props => [];
}

class FetchMyExpensesEvent extends ExpensesEvent {
  final String? month;
  const FetchMyExpensesEvent({this.month});

  @override
  List<Object?> get props => [month];
}

class SubmitExpenseClaimEvent extends ExpensesEvent {
  final double amount;
  final String category;
  final String date;
  final String? time;
  final String? notes;
  final String? receiptPhoto;
  final String? jobCode;
  final String? paymentMode;
  final String? fundSource;
  final String? referenceId;
  final String? expenseType;
  final String? employeeName;

  const SubmitExpenseClaimEvent({
    required this.amount,
    required this.category,
    required this.date,
    this.time,
    this.notes,
    this.receiptPhoto,
    this.jobCode,
    this.paymentMode,
    this.fundSource,
    this.referenceId,
    this.expenseType,
    this.employeeName,
  });

  @override
  List<Object?> get props => [
        amount,
        category,
        date,
        time,
        notes,
        receiptPhoto,
        jobCode,
        paymentMode,
        fundSource,
        referenceId,
        expenseType,
        employeeName,
      ];
}
