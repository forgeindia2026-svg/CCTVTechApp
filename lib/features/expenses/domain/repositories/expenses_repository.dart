import '../entities/expense_entity.dart';

abstract class ExpensesRepository {
  Future<List<ExpenseEntity>> getMyExpenses({String? month});
  Future<ExpenseEntity> claimExpense({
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
  });
}
