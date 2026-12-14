import '../entities/completion_data.dart';

abstract class CompletionRepository {
  Future<CompletionData> getCompletionData(String orderId);
  Future<CompletionData> submitCompletion(CompletionData completionData);
}
