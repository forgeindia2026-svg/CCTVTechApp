import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/dashboard_data.dart';
import '../../domain/usecases/get_dashboard_data_usecase.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDashboardDataUseCase getDashboardDataUseCase;

  DashboardBloc({required this.getDashboardDataUseCase})
      : super(DashboardLoadedState(DashboardData.initial())) {
    on<FetchDashboardDataEvent>(_onFetchDashboardData);
    on<RefreshDashboardDataEvent>(_onRefreshDashboardData);
  }

  Future<void> _onFetchDashboardData(
    FetchDashboardDataEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final data = await getDashboardDataUseCase.execute();
      emit(DashboardLoadedState(data));
    } catch (_) {
      // Keep existing loaded state on failure so UI is never wiped out
    }
  }

  Future<void> _onRefreshDashboardData(
    RefreshDashboardDataEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final data = await getDashboardDataUseCase.execute();
      emit(DashboardLoadedState(data));
    } catch (e) {
      emit(DashboardErrorState(e.toString()));
    }
  }
}
