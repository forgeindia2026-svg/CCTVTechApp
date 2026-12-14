class PersonalInfo {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String assignedServiceArea;
  final bool isOnline;
  final String? avatar;

  const PersonalInfo({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.assignedServiceArea,
    this.isOnline = true,
    this.avatar,
  });

  PersonalInfo copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? assignedServiceArea,
    bool? isOnline,
    String? avatar,
  }) {
    return PersonalInfo(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      assignedServiceArea: assignedServiceArea ?? this.assignedServiceArea,
      isOnline: isOnline ?? this.isOnline,
      avatar: avatar ?? this.avatar,
    );
  }
}

class ProfessionalInfo {
  final String role;
  final List<String> skills;
  final List<String> certifications;
  final String experience;
  final String currentWorkloadStatus;

  const ProfessionalInfo({
    required this.role,
    required this.skills,
    required this.certifications,
    required this.experience,
    required this.currentWorkloadStatus,
  });

  ProfessionalInfo copyWith({
    String? role,
    List<String>? skills,
    List<String>? certifications,
    String? experience,
    String? currentWorkloadStatus,
  }) {
    return ProfessionalInfo(
      role: role ?? this.role,
      skills: skills ?? this.skills,
      certifications: certifications ?? this.certifications,
      experience: experience ?? this.experience,
      currentWorkloadStatus: currentWorkloadStatus ?? this.currentWorkloadStatus,
    );
  }
}

class WorkSummary {
  final int totalJobs;
  final int completedJobs;
  final int pendingJobs;
  final double completionRate;
  final double averageRating;

  const WorkSummary({
    required this.totalJobs,
    required this.completedJobs,
    required this.pendingJobs,
    required this.completionRate,
    required this.averageRating,
  });

  WorkSummary copyWith({
    int? totalJobs,
    int? completedJobs,
    int? pendingJobs,
    double? completionRate,
    double? averageRating,
  }) {
    return WorkSummary(
      totalJobs: totalJobs ?? this.totalJobs,
      completedJobs: completedJobs ?? this.completedJobs,
      pendingJobs: pendingJobs ?? this.pendingJobs,
      completionRate: completionRate ?? this.completionRate,
      averageRating: averageRating ?? this.averageRating,
    );
  }
}

class ProfileSettings {
  final bool notificationsEnabled;
  final String languageCode;
  final String themeMode;
  final String appVersion;

  const ProfileSettings({
    this.notificationsEnabled = true,
    this.languageCode = 'en',
    this.themeMode = 'System',
    this.appVersion = 'v2.4.0 (Build 108)',
  });

  ProfileSettings copyWith({
    bool? notificationsEnabled,
    String? languageCode,
    String? themeMode,
    String? appVersion,
  }) {
    return ProfileSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      appVersion: appVersion ?? this.appVersion,
    );
  }
}

class TechnicianProfile {
  final PersonalInfo personalInfo;
  final ProfessionalInfo professionalInfo;
  final WorkSummary workSummary;
  final ProfileSettings settings;

  const TechnicianProfile({
    required this.personalInfo,
    required this.professionalInfo,
    required this.workSummary,
    required this.settings,
  });

  TechnicianProfile copyWith({
    PersonalInfo? personalInfo,
    ProfessionalInfo? professionalInfo,
    WorkSummary? workSummary,
    ProfileSettings? settings,
  }) {
    return TechnicianProfile(
      personalInfo: personalInfo ?? this.personalInfo,
      professionalInfo: professionalInfo ?? this.professionalInfo,
      workSummary: workSummary ?? this.workSummary,
      settings: settings ?? this.settings,
    );
  }
}
