import 'package:sktechapp/features/profile/domain/entities/technician_profile.dart';
import 'package:sktechapp/features/profile/domain/repositories/profile_repository.dart';

class MockProfileRepositoryImpl implements ProfileRepository {
  TechnicianProfile? _cachedProfile;

  @override
  Future<TechnicianProfile> getProfileData() async {
    await Future.delayed(const Duration(milliseconds: 250));
    _cachedProfile ??= _createMockProfile();
    return _cachedProfile!;
  }

  @override
  Future<TechnicianProfile> updateSettings({
    bool? notificationsEnabled,
    String? languageCode,
    String? themeMode,
    bool? isOnline,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _cachedProfile ??= _createMockProfile();

    final updatedSettings = _cachedProfile!.settings.copyWith(
      notificationsEnabled: notificationsEnabled,
      languageCode: languageCode,
      themeMode: themeMode,
    );

    final updatedPersonal = _cachedProfile!.personalInfo.copyWith(
      isOnline: isOnline,
    );

    _cachedProfile = _cachedProfile!.copyWith(
      settings: updatedSettings,
      personalInfo: updatedPersonal,
    );

    return _cachedProfile!;
  }

  TechnicianProfile _createMockProfile() {
    return const TechnicianProfile(
      personalInfo: PersonalInfo(
        id: 'TECH-88421',
        fullName: 'Alexander Wright',
        email: 'alexander.wright@sktech.com',
        phone: '+1 (555) 234-5678',
        assignedServiceArea: 'North Metro & Tech Park Sector 4',
        isOnline: true,
      ),
      professionalInfo: ProfessionalInfo(
        role: 'Senior Field Specialist',
        skills: [
          'CCTV & 4K NVR',
          'IP Networking & Routing',
          'Fiber Splicing',
          'Access Control Systems',
          'Hardware Troubleshooting',
        ],
        certifications: [
          'Hikvision Certified Security Associate',
          'CompTIA Network+ Certified',
          'OSHA Field Safety Certified',
        ],
        experience: '4.5 Years',
        currentWorkloadStatus: 'Active - Available for Dispatch',
      ),
      workSummary: WorkSummary(
        totalJobs: 142,
        completedJobs: 138,
        pendingJobs: 4,
        completionRate: 97.2,
        averageRating: 4.9,
      ),
      settings: ProfileSettings(
        notificationsEnabled: true,
        languageCode: 'en',
        themeMode: 'System',
        appVersion: 'v2.4.0 (Build 108)',
      ),
    );
  }
}
