import '../../domain/entities/expense_entity.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../datasources/expenses_remote_datasource.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  final ExpensesRemoteDataSource remoteDataSource;

  ExpensesRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<ExpenseEntity>> getMyExpenses({String? month}) async {
    return await remoteDataSource.getMyExpenses(month: month);
  }

  @override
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
  }) async {
    return await remoteDataSource.claimExpense(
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
