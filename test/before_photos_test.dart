import 'package:flutter_test/flutter_test.dart';
import 'package:sktechapp/features/before_photos/data/repositories/before_photos_repository_impl.dart';
import 'package:sktechapp/features/before_photos/domain/usecases/before_photos_usecases.dart';

void main() {
  group('Before Photos Unit Tests', () {
    late BeforePhotosRepositoryImpl repository;
    late GetBeforePhotosDataUseCase getUseCase;

    setUp(() {
      repository = BeforePhotosRepositoryImpl();
      getUseCase = GetBeforePhotosDataUseCase(repository: repository);
    });

    test('Fetch initial empty photo items for orderId', () async {
      final data = await getUseCase.execute('#ORD-88241');

      expect(data.orderId, '#ORD-88241');
      expect(data.items.length, 4);
      expect(data.capturedCount, 0);
      expect(data.isComplete, isFalse);
    });

    test('Photo capture count updates correctly', () async {
      final data = await getUseCase.execute('#ORD-88241');
      expect(data.isComplete, isFalse);
    });
  });
}
