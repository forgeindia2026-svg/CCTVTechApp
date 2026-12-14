import 'package:equatable/equatable.dart';
import '../../domain/entities/expense_entity.dart';

abstract class ExpensesState extends Equatable {
  const ExpensesState();

  @override
  List<Object?> get props => [];
}

class ExpensesInitial extends ExpensesState {
  const ExpensesInitial();
}

class ExpensesLoading extends ExpensesState {
  const ExpensesLoading();
}

class ExpensesLoaded extends ExpensesState {
  final List<ExpenseEntity> expenses;
  final double totalAmount;
  final double approvedAmount;
  final double pendingAmount;

  const ExpensesLoaded({
    required this.expenses,
    required this.totalAmount,
    required this.approvedAmount,
    required this.pendingAmount,
  });

  @override
  List<Object?> get props => [expenses, totalAmount, approvedAmount, pendingAmount];
}

class ExpenseClaimSuccess extends ExpensesState {
  final ExpenseEntity claimedExpense;
  const ExpenseClaimSuccess(this.claimedExpense);

  @override
  List<Object?> get props => [claimedExpense];
}

class ExpensesError extends ExpensesState {
  final String message;
  const ExpensesError(this.message);

  @override
  List<Object?> get props => [message];
}
