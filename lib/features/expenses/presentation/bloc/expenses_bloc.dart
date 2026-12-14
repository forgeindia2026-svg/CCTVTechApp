import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/expense_usecases.dart';
import 'expenses_event.dart';
import 'expenses_state.dart';

class ExpensesBloc extends Bloc<ExpensesEvent, ExpensesState> {
  final GetMyExpensesUseCase getMyExpensesUseCase;
  final ClaimExpenseUseCase claimExpenseUseCase;

  ExpensesBloc({
    required this.getMyExpensesUseCase,
    required this.claimExpenseUseCase,
  }) : super(const ExpensesInitial()) {
    on<FetchMyExpensesEvent>((event, emit) async {
      emit(const ExpensesLoading());
      try {
        final list = await getMyExpensesUseCase.execute(month: event.month);

        double total = 0;
        double approved = 0;
        double pending = 0;

        for (final item in list) {
          total += item.amount;
          if (item.isApproved) {
            approved += item.amount;
          } else if (item.isPending) {
            pending += item.amount;
          }
        }

        emit(ExpensesLoaded(
          expenses: list,
          totalAmount: total,
          approvedAmount: approved,
          pendingAmount: pending,
        ));
      } catch (e) {
        emit(ExpensesError(e.toString()));
      }
    });

    on<SubmitExpenseClaimEvent>((event, emit) async {
      emit(const ExpensesLoading());
      try {
        final claimed = await claimExpenseUseCase.execute(
          amount: event.amount,
          category: event.category,
          date: event.date,
          time: event.time,
          notes: event.notes,
          receiptPhoto: event.receiptPhoto,
          jobCode: event.jobCode,
          paymentMode: event.paymentMode,
          fundSource: event.fundSource,
          referenceId: event.referenceId,
          expenseType: event.expenseType,
          employeeName: event.employeeName,
        );
        emit(ExpenseClaimSuccess(claimed));
        add(const FetchMyExpensesEvent());
      } catch (e) {
        emit(ExpensesError(e.toString()));
      }
    });
  }
}
