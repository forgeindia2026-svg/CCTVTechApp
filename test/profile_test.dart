import 'package:flutter_test/flutter_test.dart';
import 'helpers/mock_profile_repository_impl.dart';
import 'package:sktechapp/features/profile/domain/usecases/profile_usecases.dart';
import 'package:sktechapp/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:sktechapp/features/profile/presentation/bloc/profile_event.dart';
import 'package:sktechapp/features/profile/presentation/bloc/profile_state.dart';

void main() {
  group('Phase 15 — Technician Profile & Settings Unit Tests', () {
    late MockProfileRepositoryImpl repository;
    late GetProfileDataUseCase getProfileDataUseCase;
    late UpdateProfileSettingsUseCase updateProfileSettingsUseCase;
    late ProfileBloc bloc;

    setUp(() {
      repository = MockProfileRepositoryImpl();
      getProfileDataUseCase = GetProfileDataUseCase(repository: repository);
      updateProfileSettingsUseCase = UpdateProfileSettingsUseCase(repository: repository);
      bloc = ProfileBloc(
        getProfileDataUseCase: getProfileDataUseCase,
        updateProfileSettingsUseCase: updateProfileSettingsUseCase,
      );
    });

    tearDown(() {
      bloc.close();
    });

    test('Fetch initial mock profile data', () async {
      final profile = await getProfileDataUseCase.execute();

      expect(profile.personalInfo.fullName, 'Alexander Wright');
      expect(profile.personalInfo.id, 'TECH-88421');
      expect(profile.personalInfo.email, 'alexander.wright@sktech.com');
      expect(profile.professionalInfo.role, 'Senior Field Specialist');
      expect(profile.workSummary.totalJobs, 142);
      expect(profile.workSummary.completedJobs, 138);
      expect(profile.settings.notificationsEnabled, isTrue);
    });

    test('BLoC loads profile data cleanly', () async {
      final future = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<ProfileLoadingState>(),
          isA<ProfileLoadedState>().having(
            (s) => s.profile.personalInfo.fullName,
            'fullName',
            'Alexander Wright',
          ),
        ]),
      );

      bloc.add(const FetchProfileDataEvent());

      await future;
    });

    test('Toggle notification settings in BLoC', () async {
      bloc.add(const FetchProfileDataEvent());
      await bloc.stream.firstWhere((s) => s is ProfileLoadedState);

      bloc.add(const ToggleNotificationsEvent(false));

      await expectLater(
        bloc.stream,
        emits(isA<ProfileLoadedState>().having(
          (s) => s.profile.settings.notificationsEnabled,
          'notificationsEnabled',
          isFalse,
        )),
      );
    });

    test('Change language and theme settings in BLoC', () async {
      bloc.add(const FetchProfileDataEvent());
      await bloc.stream.firstWhere((s) => s is ProfileLoadedState);

      bloc.add(const ChangeLanguageEvent('es'));
      await bloc.stream.firstWhere((s) => s is ProfileLoadedState);

      bloc.add(const ChangeThemeEvent('Dark'));

      await expectLater(
        bloc.stream,
        emits(isA<ProfileLoadedState>().having(
          (s) => s.profile.settings.themeMode,
          'themeMode',
          'Dark',
        )),
      );
    });

    test('Toggle availability online status in BLoC', () async {
      bloc.add(const FetchProfileDataEvent());
      await bloc.stream.firstWhere((s) => s is ProfileLoadedState);

      bloc.add(const ToggleAvailabilityStatusEvent(false));

      await expectLater(
        bloc.stream,
        emits(isA<ProfileLoadedState>().having(
          (s) => s.profile.personalInfo.isOnline,
          'isOnline',
          isFalse,
        )),
      );
    });
  });
}
