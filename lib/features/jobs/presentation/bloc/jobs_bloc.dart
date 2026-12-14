import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/job_item.dart';
import '../../data/repositories/jobs_repository_impl.dart';

// Events
abstract class JobsEvent {}

class LoadJobsEvent extends JobsEvent {
  final String? filterStatus;
  LoadJobsEvent({this.filterStatus});
}

class FilterJobsCategoryEvent extends JobsEvent {
  final int categoryIndex; // 0: All, 1: Orders, 2: Client Visits, 3: Tasks, 4: Service Requests
  FilterJobsCategoryEvent(this.categoryIndex);
}

class FilterJobsKpiEvent extends JobsEvent {
  final String kpiFilter; // 'ALL', 'PENDING_START', 'ACCEPTED', 'DECLINED', 'IN_PROGRESS', 'COMPLETED', 'APPROVED'
  FilterJobsKpiEvent(this.kpiFilter);
}

class AcceptJobEvent extends JobsEvent {
  final String jobId;
  AcceptJobEvent(this.jobId);
}

class DeclineJobEvent extends JobsEvent {
  final String jobId;
  DeclineJobEvent(this.jobId);
}

class StartJobEvent extends JobsEvent {
  final String jobId;
  StartJobEvent(this.jobId);
}

// States
abstract class JobsState {}

class JobsInitialState extends JobsState {}

class JobsLoadingState extends JobsState {}

class JobsLoadedState extends JobsState {
  final List<JobItem> allJobs;
  final List<JobItem> filteredJobs;
  final int selectedCategoryIndex;
  final String activeKpiFilter;

  JobsLoadedState({
    required this.allJobs,
    required this.filteredJobs,
    required this.selectedCategoryIndex,
    this.activeKpiFilter = 'ALL',
  });

  JobsLoadedState copyWith({
    List<JobItem>? allJobs,
    List<JobItem>? filteredJobs,
    int? selectedCategoryIndex,
    String? activeKpiFilter,
  }) {
    return JobsLoadedState(
      allJobs: allJobs ?? this.allJobs,
      filteredJobs: filteredJobs ?? this.filteredJobs,
      selectedCategoryIndex: selectedCategoryIndex ?? this.selectedCategoryIndex,
      activeKpiFilter: activeKpiFilter ?? this.activeKpiFilter,
    );
  }
}

class JobsErrorState extends JobsState {
  final String message;
  JobsErrorState(this.message);
}

// Bloc
class JobsBloc extends Bloc<JobsEvent, JobsState> {
  final JobsRepository repository;

  JobsBloc({required this.repository})
      : super(JobsLoadedState(
          allJobs: const [],
          filteredJobs: const [],
          selectedCategoryIndex: 0,
        )) {
    on<LoadJobsEvent>(_onLoadJobs);
    on<FilterJobsCategoryEvent>(_onFilterCategory);
    on<FilterJobsKpiEvent>(_onFilterKpi);
    on<AcceptJobEvent>(_onAcceptJob);
    on<DeclineJobEvent>(_onDeclineJob);
    on<StartJobEvent>(_onStartJob);
  }

  Future<void> _onLoadJobs(LoadJobsEvent event, Emitter<JobsState> emit) async {
    try {
      final jobs = await repository.getJobs(status: event.filterStatus);
      emit(JobsLoadedState(
        allJobs: jobs,
        filteredJobs: jobs,
        selectedCategoryIndex: 0,
      ));
    } catch (e) {
      // If error, preserve state or emit empty
      if (state is! JobsLoadedState) {
        emit(JobsLoadedState(
          allJobs: const [],
          filteredJobs: const [],
          selectedCategoryIndex: 0,
        ));
      }
    }
  }

  void _onFilterCategory(FilterJobsCategoryEvent event, Emitter<JobsState> emit) {
    if (state is JobsLoadedState) {
      final current = state as JobsLoadedState;
      final index = event.categoryIndex;
      List<JobItem> filtered;

      switch (index) {
        case 1: // Orders
          filtered = current.allJobs.where((j) => j.jobType == JobType.order).toList();
          break;
        case 2: // Client Visits
          filtered = current.allJobs.where((j) => j.jobType == JobType.clientVisit).toList();
          break;
        case 3: // Tasks
          filtered = current.allJobs.where((j) => j.jobType == JobType.task).toList();
          break;
        case 4: // Service Requests
          filtered = current.allJobs.where((j) => j.jobType == JobType.serviceRequest).toList();
          break;
        case 0: // All Jobs
        default:
          filtered = current.allJobs;
          break;
      }

      emit(current.copyWith(
        filteredJobs: filtered,
        selectedCategoryIndex: index,
        activeKpiFilter: 'ALL',
      ));
    }
  }

  void _onFilterKpi(FilterJobsKpiEvent event, Emitter<JobsState> emit) {
    if (state is JobsLoadedState) {
      final current = state as JobsLoadedState;
      final kpi = event.kpiFilter;
      List<JobItem> filtered;

      switch (kpi) {
        case 'PENDING_START':
          filtered = current.allJobs.where((j) => (j.status == JobItemStatus.pending || j.status == JobItemStatus.assigned) && j.acceptanceStatus != 'DECLINED').toList();
          break;
        case 'ACCEPTED':
          filtered = current.allJobs.where((j) => j.acceptanceStatus == 'ACCEPTED' || j.status == JobItemStatus.inProgress || j.status == JobItemStatus.completed).toList();
          break;
        case 'DECLINED':
          filtered = current.allJobs.where((j) => j.acceptanceStatus == 'DECLINED' || j.status == JobItemStatus.cancelled).toList();
          break;
        case 'IN_PROGRESS':
          filtered = current.allJobs.where((j) => j.status == JobItemStatus.inProgress).toList();
          break;
        case 'COMPLETED':
          filtered = current.allJobs.where((j) => j.status == JobItemStatus.completed).toList();
          break;
        case 'APPROVED':
          filtered = current.allJobs.where((j) => j.adminApproved).toList();
          break;
        case 'ALL':
        default:
          filtered = current.allJobs;
          break;
      }

      emit(current.copyWith(
        filteredJobs: filtered,
        activeKpiFilter: kpi,
      ));
    }
  }

  Future<void> _onAcceptJob(AcceptJobEvent event, Emitter<JobsState> emit) async {
    // 1. Instant optimistic update on 1st tap (0ms delay)
    if (state is JobsLoadedState) {
      final current = state as JobsLoadedState;
      final cleanTargetId = event.jobId.replaceAll('#', '').trim();
      final updatedAll = current.allJobs.map((j) {
        final cleanJId = j.id.replaceAll('#', '').trim();
        final cleanJCode = j.code.replaceAll('#', '').trim();
        if (cleanJId == cleanTargetId || cleanJCode == cleanTargetId) {
          return j.copyWith(
            acceptanceStatus: 'ACCEPTED',
            status: j.status == JobItemStatus.pending ? JobItemStatus.assigned : j.status,
          );
        }
        return j;
      }).toList();

      final updatedFiltered = current.filteredJobs.map((j) {
        final cleanJId = j.id.replaceAll('#', '').trim();
        final cleanJCode = j.code.replaceAll('#', '').trim();
        if (cleanJId == cleanTargetId || cleanJCode == cleanTargetId) {
          return j.copyWith(
            acceptanceStatus: 'ACCEPTED',
            status: j.status == JobItemStatus.pending ? JobItemStatus.assigned : j.status,
          );
        }
        return j;
      }).toList();

      emit(current.copyWith(
        allJobs: updatedAll,
        filteredJobs: updatedFiltered,
      ));
    }

    // 2. Perform network call in background and reload
    try {
      await repository.acceptJob(event.jobId);
    } catch (_) {}
    add(LoadJobsEvent());
  }

  Future<void> _onDeclineJob(DeclineJobEvent event, Emitter<JobsState> emit) async {
    if (state is JobsLoadedState) {
      final current = state as JobsLoadedState;
      final cleanTargetId = event.jobId.replaceAll('#', '').trim();
      final updatedAll = current.allJobs.map((j) {
        final cleanJId = j.id.replaceAll('#', '').trim();
        final cleanJCode = j.code.replaceAll('#', '').trim();
        if (cleanJId == cleanTargetId || cleanJCode == cleanTargetId) {
          return j.copyWith(acceptanceStatus: 'DECLINED');
        }
        return j;
      }).toList();

      final updatedFiltered = current.filteredJobs.map((j) {
        final cleanJId = j.id.replaceAll('#', '').trim();
        final cleanJCode = j.code.replaceAll('#', '').trim();
        if (cleanJId == cleanTargetId || cleanJCode == cleanTargetId) {
          return j.copyWith(acceptanceStatus: 'DECLINED');
        }
        return j;
      }).toList();

      emit(current.copyWith(
        allJobs: updatedAll,
        filteredJobs: updatedFiltered,
      ));
    }

    try {
      await repository.declineJob(event.jobId);
    } catch (_) {}
    add(LoadJobsEvent());
  }

  Future<void> _onStartJob(StartJobEvent event, Emitter<JobsState> emit) async {
    await repository.startJob(event.jobId);
    add(LoadJobsEvent());
  }
}
