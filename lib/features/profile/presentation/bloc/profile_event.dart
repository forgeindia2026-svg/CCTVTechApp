abstract class ProfileEvent {
  const ProfileEvent();
}

class FetchProfileDataEvent extends ProfileEvent {
  const FetchProfileDataEvent();
}

class ToggleNotificationsEvent extends ProfileEvent {
  final bool enabled;

  const ToggleNotificationsEvent(this.enabled);
}

class ChangeLanguageEvent extends ProfileEvent {
  final String languageCode;

  const ChangeLanguageEvent(this.languageCode);
}

class ChangeThemeEvent extends ProfileEvent {
  final String themeMode;

  const ChangeThemeEvent(this.themeMode);
}

class ToggleAvailabilityStatusEvent extends ProfileEvent {
  final bool isOnline;

  const ToggleAvailabilityStatusEvent(this.isOnline);
}
