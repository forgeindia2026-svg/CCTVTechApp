import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/usecases/attendance_usecases.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final GetTodayAttendanceUseCase getTodayAttendanceUseCase;
  final PunchInUseCase punchInUseCase;
  final PunchOutUseCase punchOutUseCase;
  final GetAttendanceHistoryUseCase getAttendanceHistoryUseCase;

  static AttendanceEntity? _cachedTodayAttendance;
  static List<AttendanceEntity> _cachedHistory = [];

  AttendanceBloc({
    required this.getTodayAttendanceUseCase,
    required this.punchInUseCase,
    required this.punchOutUseCase,
    required this.getAttendanceHistoryUseCase,
  }) : super(_cachedTodayAttendance != null
            ? AttendanceLoaded(_cachedTodayAttendance, history: _cachedHistory)
            : (_cachedHistory.isNotEmpty
                ? AttendanceHistoryLoaded(_cachedHistory, todayAttendance: _cachedTodayAttendance)
                : const AttendanceInitial())) {
    on<FetchTodayAttendanceEvent>((event, emit) async {
      if (_cachedTodayAttendance != null) {
        emit(AttendanceLoaded(_cachedTodayAttendance, history: _cachedHistory));
      } else if (_cachedHistory.isEmpty) {
        emit(const AttendanceLoading());
      }
      try {
        final attendance = await getTodayAttendanceUseCase.execute();
        if (attendance != null) {
          _cachedTodayAttendance = attendance;
        } else if (_cachedTodayAttendance == null && _cachedHistory.isNotEmpty) {
          final now = DateTime.now();
          final todayStr = DateFormat('yyyy-MM-dd').format(now);
          for (final item in _cachedHistory) {
            final cleanDate = item.date.split('T')[0];
            if (cleanDate == todayStr) {
              _cachedTodayAttendance = item;
              break;
            }
          }
        }
        emit(AttendanceLoaded(_cachedTodayAttendance, history: _cachedHistory));
      } catch (e) {
        if (_cachedTodayAttendance != null || _cachedHistory.isNotEmpty) {
          emit(AttendanceLoaded(_cachedTodayAttendance, history: _cachedHistory));
        } else {
          emit(AttendanceError(e.toString()));
        }
      }
    });

    on<SubmitPunchInEvent>((event, emit) async {
      emit(const AttendanceLoading());
      try {
        final attendance = await punchInUseCase.execute(
          punchInPhoto: event.punchInPhoto,
          location: event.location,
          latitude: event.latitude,
          longitude: event.longitude,
        );
        _cachedTodayAttendance = attendance;
        emit(AttendanceActionSuccess(attendance, history: _cachedHistory));
        emit(AttendanceLoaded(_cachedTodayAttendance, history: _cachedHistory));
      } catch (e) {
        emit(AttendanceError(e.toString()));
      }
    });

    on<SubmitPunchOutEvent>((event, emit) async {
      emit(const AttendanceLoading());
      try {
        final attendance = await punchOutUseCase.execute(
          notes: event.notes, 
          voiceNoteUrl: event.voiceNoteUrl,
          checkOutLocation: event.checkOutLocation,
          checkOutLatitude: event.checkOutLatitude,
          checkOutLongitude: event.checkOutLongitude,
        );
        _cachedTodayAttendance = attendance;
        emit(AttendanceActionSuccess(attendance, history: _cachedHistory));
        emit(AttendanceLoaded(_cachedTodayAttendance, history: _cachedHistory));
      } catch (e) {
        emit(AttendanceError(e.toString()));
      }
    });

    on<FetchAttendanceHistoryEvent>((event, emit) async {
      if (_cachedHistory.isNotEmpty) {
        emit(AttendanceHistoryLoaded(_cachedHistory, todayAttendance: _cachedTodayAttendance));
      } else if (_cachedTodayAttendance == null) {
        emit(const AttendanceLoading());
      }
      try {
        final history = await getAttendanceHistoryUseCase.execute();
        _cachedHistory = history;
        if (_cachedTodayAttendance == null && history.isNotEmpty) {
          final now = DateTime.now();
          final todayStr = DateFormat('yyyy-MM-dd').format(now);
          for (final item in history) {
            final cleanDate = item.date.split('T')[0];
            if (cleanDate == todayStr) {
              _cachedTodayAttendance = item;
              break;
            }
          }
        }
        emit(AttendanceHistoryLoaded(_cachedHistory, todayAttendance: _cachedTodayAttendance));
      } catch (e) {
        if (_cachedHistory.isNotEmpty || _cachedTodayAttendance != null) {
          emit(AttendanceHistoryLoaded(_cachedHistory, todayAttendance: _cachedTodayAttendance));
        } else {
          emit(AttendanceError(e.toString()));
        }
      }
    });
  }
}
