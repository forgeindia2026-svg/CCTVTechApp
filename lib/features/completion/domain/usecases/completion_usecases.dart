import '../entities/completion_data.dart';
import '../repositories/completion_repository.dart';

class GetCompletionDataUseCase {
  final CompletionRepository repository;

  GetCompletionDataUseCase({required this.repository});

  Future<CompletionData> execute(String orderId) {
    return repository.getCompletionData(orderId);
  }
}

class SubmitCompletionUseCase {
  final CompletionRepository repository;

  SubmitCompletionUseCase({required this.repository});

  Future<CompletionData> execute(CompletionData completionData) {
    return repository.submitCompletion(completionData);
  }
}
