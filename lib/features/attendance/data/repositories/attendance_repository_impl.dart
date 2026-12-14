import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_datasource.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource remoteDataSource;

  AttendanceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<AttendanceEntity?> getTodayAttendance() async {
    return await remoteDataSource.getTodayAttendance();
  }

  @override
  Future<AttendanceEntity> punchIn({
    String? punchInPhoto,
    String? location,
    double? latitude,
    double? longitude,
  }) async {
    return await remoteDataSource.punchIn(
      punchInPhoto: punchInPhoto,
      location: location,
      latitude: latitude,
      longitude: longitude,
    );
  }

  @override
  Future<AttendanceEntity> punchOut({
    required String notes,
    required String voiceNoteUrl,
    String? checkOutLocation,
    double? checkOutLatitude,
    double? checkOutLongitude,
  }) async {
    return await remoteDataSource.punchOut(
      notes: notes,
      voiceNoteUrl: voiceNoteUrl,
      checkOutLocation: checkOutLocation,
      checkOutLatitude: checkOutLatitude,
      checkOutLongitude: checkOutLongitude,
    );
  }

  @override
  Future<List<AttendanceEntity>> getAttendanceHistory() async {
    return await remoteDataSource.getAttendanceHistory();
  }
}
