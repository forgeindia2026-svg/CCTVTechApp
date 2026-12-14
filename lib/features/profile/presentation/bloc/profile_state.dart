import '../../domain/entities/technician_profile.dart';

abstract class ProfileState {
  const ProfileState();
}

class ProfileInitialState extends ProfileState {
  const ProfileInitialState();
}

class ProfileLoadingState extends ProfileState {
  const ProfileLoadingState();
}

class ProfileLoadedState extends ProfileState {
  final TechnicianProfile profile;

  const ProfileLoadedState(this.profile);
}

class ProfileErrorState extends ProfileState {
  final String message;

  const ProfileErrorState(this.message);
}
