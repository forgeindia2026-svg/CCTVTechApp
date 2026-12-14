import '../../domain/entities/job_item.dart';
import '../datasources/jobs_remote_datasource.dart';

abstract class JobsRepository {
  Future<List<JobItem>> getJobs({String? status, String? category});
  Future<bool> acceptJob(String jobId);
  Future<bool> declineJob(String jobId);
  Future<bool> startJob(String jobId);
  Future<bool> submitDailyReport({
    required String jobCode,
    required String status,
    required String workDescription,
    List<String> beforePhotos,
    List<String> afterPhotos,
  });
}

class JobsRepositoryImpl implements JobsRepository {
  final JobsRemoteDataSource remoteDataSource;

  JobsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<JobItem>> getJobs({String? status, String? category}) async {
    return await remoteDataSource.fetchJobs(status: status, category: category);
  }

  @override
  Future<bool> acceptJob(String jobId) async {
    return await remoteDataSource.acceptJob(jobId);
  }

  @override
  Future<bool> declineJob(String jobId) async {
    return await remoteDataSource.declineJob(jobId);
  }

  @override
  Future<bool> startJob(String jobId) async {
    return await remoteDataSource.startJob(jobId);
  }

  @override
  Future<bool> submitDailyReport({
    required String jobCode,
    required String status,
    required String workDescription,
    List<String> beforePhotos = const [],
    List<String> afterPhotos = const [],
  }) async {
    return await remoteDataSource.submitDailyReport(
      jobCode: jobCode,
      status: status,
      workDescription: workDescription,
      beforePhotos: beforePhotos,
      afterPhotos: afterPhotos,
    );
  }
}
