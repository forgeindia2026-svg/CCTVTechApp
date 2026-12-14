import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/profile_usecases.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileDataUseCase getProfileDataUseCase;
  final UpdateProfileSettingsUseCase updateProfileSettingsUseCase;

  ProfileBloc({
    required this.getProfileDataUseCase,
    required this.updateProfileSettingsUseCase,
  }) : super(const ProfileInitialState()) {
    on<FetchProfileDataEvent>(_onFetchProfileData);
    on<ToggleNotificationsEvent>(_onToggleNotifications);
    on<ChangeLanguageEvent>(_onChangeLanguage);
    on<ChangeThemeEvent>(_onChangeTheme);
    on<ToggleAvailabilityStatusEvent>(_onToggleAvailabilityStatus);
  }

  Future<void> _onFetchProfileData(
    FetchProfileDataEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is! ProfileLoadedState) {
      emit(const ProfileLoadingState());
    }
    try {
      final profile = await getProfileDataUseCase.execute();
      emit(ProfileLoadedState(profile));
    } catch (e) {
      if (state is! ProfileLoadedState) {
        emit(ProfileErrorState(e.toString()));
      }
    }
  }

  Future<void> _onToggleNotifications(
    ToggleNotificationsEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final updatedProfile = await updateProfileSettingsUseCase.execute(
        notificationsEnabled: event.enabled,
      );
      emit(ProfileLoadedState(updatedProfile));
    } catch (e) {
      emit(ProfileErrorState('Failed to update notification settings: ${e.toString()}'));
    }
  }

  Future<void> _onChangeLanguage(
    ChangeLanguageEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final updatedProfile = await updateProfileSettingsUseCase.execute(
        languageCode: event.languageCode,
      );
      emit(ProfileLoadedState(updatedProfile));
    } catch (e) {
      emit(ProfileErrorState('Failed to update language setting: ${e.toString()}'));
    }
  }

  Future<void> _onChangeTheme(
    ChangeThemeEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final updatedProfile = await updateProfileSettingsUseCase.execute(
        themeMode: event.themeMode,
      );
      emit(ProfileLoadedState(updatedProfile));
    } catch (e) {
      emit(ProfileErrorState('Failed to update theme setting: ${e.toString()}'));
    }
  }

  Future<void> _onToggleAvailabilityStatus(
    ToggleAvailabilityStatusEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      final updatedProfile = await updateProfileSettingsUseCase.execute(
        isOnline: event.isOnline,
      );
      emit(ProfileLoadedState(updatedProfile));
    } catch (e) {
      emit(ProfileErrorState('Failed to update availability status: ${e.toString()}'));
    }
  }
}
