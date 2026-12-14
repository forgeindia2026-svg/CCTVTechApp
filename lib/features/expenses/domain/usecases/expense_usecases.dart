import '../entities/expense_entity.dart';
import '../repositories/expenses_repository.dart';

class GetMyExpensesUseCase {
  final ExpensesRepository repository;
  GetMyExpensesUseCase(this.repository);

  Future<List<ExpenseEntity>> execute({String? month}) {
    return repository.getMyExpenses(month: month);
  }
}

class ClaimExpenseUseCase {
  final ExpensesRepository repository;
  ClaimExpenseUseCase(this.repository);

  Future<ExpenseEntity> execute({
    required double amount,
    required String category,
    required String date,
    String? time,
    String? notes,
    String? receiptPhoto,
    String? jobCode,
    String? paymentMode,
    String? fundSource,
    String? referenceId,
    String? expenseType,
    String? employeeName,
  }) {
    return repository.claimExpense(
      amount: amount,
      category: category,
      date: date,
      time: time,
      notes: notes,
      receiptPhoto: receiptPhoto,
      jobCode: jobCode,
      paymentMode: paymentMode,
      fundSource: fundSource,
      referenceId: referenceId,
      expenseType: expenseType,
      employeeName: employeeName,
    );
  }
}
