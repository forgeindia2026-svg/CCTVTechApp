import 'package:equatable/equatable.dart';
import '../../domain/entities/attendance_entity.dart';

abstract class AttendanceState extends Equatable {
  const AttendanceState();

  @override
  List<Object?> get props => [];
}

class AttendanceInitial extends AttendanceState {
  const AttendanceInitial();
}

class AttendanceLoading extends AttendanceState {
  const AttendanceLoading();
}

class AttendanceLoaded extends AttendanceState {
  final AttendanceEntity? attendance;
  final List<AttendanceEntity> history;
  const AttendanceLoaded(this.attendance, {this.history = const []});

  @override
  List<Object?> get props => [attendance, history];
}

class AttendanceError extends AttendanceState {
  final String message;
  const AttendanceError(this.message);

  @override
  List<Object?> get props => [message];
}

class AttendanceActionSuccess extends AttendanceState {
  final AttendanceEntity attendance;
  final List<AttendanceEntity> history;
  const AttendanceActionSuccess(this.attendance, {this.history = const []});

  @override
  List<Object?> get props => [attendance, history];
}

class AttendanceHistoryLoaded extends AttendanceState {
  final List<AttendanceEntity> history;
  final AttendanceEntity? todayAttendance;
  const AttendanceHistoryLoaded(this.history, {this.todayAttendance});

  @override
  List<Object?> get props => [history, todayAttendance];
}
