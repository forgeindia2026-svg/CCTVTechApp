import 'package:equatable/equatable.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

class FetchTodayAttendanceEvent extends AttendanceEvent {
  const FetchTodayAttendanceEvent();
}

class SubmitPunchInEvent extends AttendanceEvent {
  final String? punchInPhoto;
  final String? location;
  final double? latitude;
  final double? longitude;

  const SubmitPunchInEvent({
    this.punchInPhoto,
    this.location,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [punchInPhoto, location, latitude, longitude];
}

class SubmitPunchOutEvent extends AttendanceEvent {
  final String notes;
  final String voiceNoteUrl;
  final String? checkOutLocation;
  final double? checkOutLatitude;
  final double? checkOutLongitude;

  const SubmitPunchOutEvent({
    required this.notes,
    required this.voiceNoteUrl,
    this.checkOutLocation,
    this.checkOutLatitude,
    this.checkOutLongitude,
  });

  @override
  List<Object?> get props => [notes, voiceNoteUrl, checkOutLocation, checkOutLatitude, checkOutLongitude];
}

class FetchAttendanceHistoryEvent extends AttendanceEvent {
  const FetchAttendanceHistoryEvent();
}
