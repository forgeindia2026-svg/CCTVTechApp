import 'package:flutter/foundation.dart';
import '../../domain/entities/work_progress_data.dart';

@immutable
abstract class WorkProgressState {
  const WorkProgressState();
}

class WorkProgressInitialState extends WorkProgressState {
  const WorkProgressInitialState();
}

class WorkProgressLoadingState extends WorkProgressState {
  const WorkProgressLoadingState();
}

class WorkProgressLoadedState extends WorkProgressState {
  final WorkProgressData data;

  const WorkProgressLoadedState(this.data);
}

class WorkProgressErrorState extends WorkProgressState {
  final String message;

  const WorkProgressErrorState(this.message);
}
