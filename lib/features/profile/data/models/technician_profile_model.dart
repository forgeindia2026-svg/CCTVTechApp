import '../../domain/entities/technician_profile.dart';

class TechnicianProfileModel extends TechnicianProfile {
  const TechnicianProfileModel({
    required super.personalInfo,
    required super.professionalInfo,
    required super.workSummary,
    required super.settings,
  });

  factory TechnicianProfileModel.fromJson(Map<String, dynamic> json) {
    return TechnicianProfileModel(
      personalInfo: PersonalInfoModel.fromJson(json),
      professionalInfo: ProfessionalInfoModel.fromJson(json),
      workSummary: WorkSummaryModel.fromJson(json),
      settings: ProfileSettingsModel.fromJson(json),
    );
  }
}

class PersonalInfoModel extends PersonalInfo {
  const PersonalInfoModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.phone,
    required super.assignedServiceArea,
    super.isOnline = true,
    super.avatar,
  });

  factory PersonalInfoModel.fromJson(Map<String, dynamic> json) {
    final address = json['address'];
    final assignedArea = (address != null && address.toString().trim().isNotEmpty)
        ? address.toString()
        : 'Hosur / Krishnagiri / Bangalore';

    return PersonalInfoModel(
      id: json['_id'] ?? json['id'] ?? '',
      fullName: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      assignedServiceArea: assignedArea,
      isOnline: json['isAvailable'] ?? json['isActive'] ?? true,
      avatar: json['avatar'] as String?,
    );
  }
}

class ProfessionalInfoModel extends ProfessionalInfo {
  const ProfessionalInfoModel({
    required super.role,
    required super.skills,
    required super.certifications,
    required super.experience,
    required super.currentWorkloadStatus,
  });

  factory ProfessionalInfoModel.fromJson(Map<String, dynamic> json) {
    final rawSkills = json['specialties'] ?? json['skills'];
    final List<String> skillsList = (rawSkills is List)
        ? rawSkills.map((e) => e.toString()).toList()
        : ['CCTV Technician', 'IP Cameras', 'NVR/DVR Config'];

    final rawCerts = json['certifications'];
    final List<String> certsList = (rawCerts is List)
        ? rawCerts.map((e) => e.toString()).toList()
        : ['Certified CCTV Technician Level 2'];

    return ProfessionalInfoModel(
      role: json['role'] ?? 'TECHNICIAN',
      skills: skillsList.isNotEmpty ? skillsList : ['CCTV Technician', 'IP Cameras', 'NVR/DVR Config'],
      certifications: certsList,
      experience: json['experience'] ?? '3+ Years Field Experience',
      currentWorkloadStatus: (json['isAvailable'] ?? true) ? 'Active - Available for Dispatch' : 'Busy',
    );
  }
}

class WorkSummaryModel extends WorkSummary {
  const WorkSummaryModel({
    required super.totalJobs,
    required super.completedJobs,
    required super.pendingJobs,
    required super.completionRate,
    required super.averageRating,
  });

  factory WorkSummaryModel.fromJson(Map<String, dynamic> json) {
    return WorkSummaryModel(
      totalJobs: json['totalJobs'] ?? json['completedJobsCount'] ?? 0,
      completedJobs: json['completedJobsCount'] ?? 0,
      pendingJobs: json['pendingJobs'] ?? 0,
      completionRate: (json['completionRate'] ?? 100.0).toDouble(),
      averageRating: (json['rating'] ?? 5.0).toDouble(),
    );
  }
}

class ProfileSettingsModel extends ProfileSettings {
  const ProfileSettingsModel({
    super.notificationsEnabled = true,
    super.languageCode = 'en',
    super.themeMode = 'System',
    super.appVersion = 'v2.4.0 (Build 108)',
  });

  factory ProfileSettingsModel.fromJson(Map<String, dynamic> json) {
    return ProfileSettingsModel(
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      languageCode: json['languageCode'] ?? 'en',
      themeMode: json['themeMode'] ?? 'System',
      appVersion: json['appVersion'] ?? 'v2.4.0 (Build 108)',
    );
  }
}
