// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SK Tech';

  @override
  String get splashTitle => 'SK Technology';

  @override
  String get splashSubtitle => 'Technician Mobile Portal';

  @override
  String get placeholderScreenTitle => 'Feature Placeholder';

  @override
  String get placeholderScreenMessage =>
      'This module is under foundation setup.';

  @override
  String get errorNetwork =>
      'A network error occurred. Please check your connectivity.';

  @override
  String get errorServer => 'Server error occurred. Please try again later.';

  @override
  String get errorUnauthorized => 'Session expired. Please log in again.';

  @override
  String get errorUnknown => 'An unexpected error occurred.';

  @override
  String get retry => 'Retry';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get loginSubtitle => 'Sign in to access your field technician portal';

  @override
  String get employeeIdLabel => 'Employee ID or Email';

  @override
  String get employeeIdHint => 'Enter your Employee ID (e.g. TECH-24058)';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get rememberMe => 'Remember Me';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get loginButton => 'Sign In';

  @override
  String get supportText => 'Need assistance? Contact SK Support Team';

  @override
  String get demoCredentialsTitle => 'Demo Credentials (Tap to fill)';

  @override
  String get forgotPasswordTitle => 'Reset Password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your registered Employee ID or email to receive reset instructions.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get backToLogin => 'Back to Sign In';

  @override
  String get resetSuccessTitle => 'Instructions Sent';

  @override
  String get resetSuccessMessage =>
      'Password reset instructions have been sent to your account email.';

  @override
  String get invalidEmployeeId => 'Please enter a valid Employee ID or Email';

  @override
  String get invalidPassword => 'Password must be at least 6 characters';

  @override
  String get invalidCredentials => 'Invalid Employee ID or password';

  @override
  String get greetingMorning => 'Good Morning';

  @override
  String get onlineStatus => 'Online / Active';

  @override
  String get todaysOverview => 'Today\'s Overview';

  @override
  String get kpiAssigned => 'Assigned';

  @override
  String get kpiInProgress => 'In Progress';

  @override
  String get kpiCompleted => 'Completed';

  @override
  String get kpiPending => 'Pending';

  @override
  String get activeJob => 'Active Job';

  @override
  String get continueWork => 'Continue Work';

  @override
  String get viewDetails => 'View Details';

  @override
  String get estimatedTime => 'Est. Remaining:';

  @override
  String get todaysSchedule => 'Today\'s Schedule';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get scanEquipment => 'Scan Equipment';

  @override
  String get dailyReport => 'Daily Report';

  @override
  String get uploadPhotos => 'Upload Photos';

  @override
  String get contactAdmin => 'Contact Admin';

  @override
  String get performanceSummary => 'Performance Summary';

  @override
  String get completionRate => 'Completion Rate';

  @override
  String get avgRating => 'Average Rating';

  @override
  String get hoursWorked => 'Hours Worked';

  @override
  String get navHome => 'Home';

  @override
  String get navOrders => 'Orders';

  @override
  String get navWork => 'Work';

  @override
  String get navReports => 'Reports';

  @override
  String get navProfile => 'Profile';

  @override
  String get myOrdersTitle => 'My Orders';

  @override
  String get searchHint => 'Search Order ID, Customer, Title...';

  @override
  String get filterAll => 'All';

  @override
  String get filterAssigned => 'Assigned';

  @override
  String get filterAccepted => 'Accepted';

  @override
  String get filterInProgress => 'In Progress';

  @override
  String get filterPending => 'Pending';

  @override
  String get filterCompleted => 'Completed';

  @override
  String get noOrdersFound => 'No Orders Found';

  @override
  String get noOrdersMessage =>
      'No service orders match your current filter or search criteria.';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get orderDetailsTitle => 'Order Details';

  @override
  String get customerDetails => 'Customer Details';

  @override
  String get locationTitle => 'Installation Location';

  @override
  String get scheduleDetails => 'Schedule Details';

  @override
  String get equipmentDetails => 'Equipment / Installation';

  @override
  String get installationProgress => 'Installation Progress';

  @override
  String get notesTitle => 'Notes & Instructions';

  @override
  String get customerNotes => 'Customer Notes';

  @override
  String get adminInstructions => 'Admin Instructions';

  @override
  String get actionStartWork => 'Start Work';

  @override
  String get actionPauseWork => 'Pause Work';

  @override
  String get actionResumeWork => 'Resume Work';

  @override
  String get actionNavigate => 'Navigate';

  @override
  String get actionCall => 'Call';

  @override
  String get actionMessage => 'Message';

  @override
  String get orderNotFoundTitle => 'Order Not Found';

  @override
  String get orderNotFoundMessage =>
      'The requested service order details could not be located.';

  @override
  String get workProgressTitle => 'Work Progress';

  @override
  String get workSummaryTitle => 'Work Summary';

  @override
  String get installationStagesTitle => 'Installation Stages';

  @override
  String get stageBeforeInstallation => 'Before Installation';

  @override
  String get stageInspection => 'Inspection';

  @override
  String get stageInstallation => 'Installation';

  @override
  String get stageTesting => 'Testing';

  @override
  String get stageCompletion => 'Completion';

  @override
  String get actionBeforePhotos => 'Before Photos';

  @override
  String get actionAddNote => 'Add Note';

  @override
  String get workNotesLabel => 'Technician Work Notes';

  @override
  String get workNotesHint =>
      'Enter progress updates, cable length used, or field notes...';

  @override
  String get startTime => 'Start Time';

  @override
  String get elapsedTime => 'Elapsed Time';

  @override
  String get currentStage => 'Current Stage';

  @override
  String get statusNotStarted => 'Not Started';

  @override
  String get statusPaused => 'Paused';

  @override
  String get beforePhotosTitle => 'Before Installation Photos';

  @override
  String get beforePhotosInstruction =>
      'Please capture photos of the existing site and equipment conditions prior to beginning installation work.';

  @override
  String get areaSiteOverview => 'Site Overview';

  @override
  String get areaExistingEquipment => 'Existing Equipment';

  @override
  String get areaInstallationArea => 'Installation Area';

  @override
  String get areaWiringConnection => 'Wiring / Connection Area';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get retakePhoto => 'Retake';

  @override
  String get deletePhoto => 'Delete';

  @override
  String get continueToInspection => 'Continue to Inspection';

  @override
  String photosCapturedCount(int current, int total) {
    return 'Captured $current / Required $total';
  }

  @override
  String get cameraPermissionDenied =>
      'Camera permission was denied. Please grant permission in device settings.';

  @override
  String get dailyReportsTitle => 'Daily Reports';

  @override
  String get addReport => 'Add Report';

  @override
  String get todaysReportTitle => 'Today\'s Report Status';

  @override
  String get reportStatusNotSubmitted => 'Not Submitted';

  @override
  String get reportStatusDraft => 'Draft';

  @override
  String get reportStatusSubmitted => 'Submitted';

  @override
  String get submitDailyReport => 'Submit Daily Report';

  @override
  String get reportHistoryTitle => 'Report History';

  @override
  String get noActiveJobTitle => 'No Active Job';

  @override
  String get noActiveJobMessage =>
      'You currently have no active work assigned. Check back later or review your assigned orders.';

  @override
  String get activeWorkTitle => 'Active Work';

  @override
  String get siteInspectionTitle => 'Site Inspection';

  @override
  String get siteInfoTitle => 'Site Information';

  @override
  String get installationChecklistTitle => 'Installation Checklist';

  @override
  String get issueReportingTitle => 'Issue Details';

  @override
  String get materialsCheckTitle => 'Required Materials Check';

  @override
  String get inspectionSummaryTitle => 'Inspection Summary';

  @override
  String get readyForInstallation => 'Ready for Installation';

  @override
  String get issuesRequireAttention => 'Issues Require Attention';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusPassed => 'Passed';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusNotApplicable => 'N/A';

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusMissing => 'Missing';

  @override
  String get issueDescriptionLabel => 'Issue Description';

  @override
  String get issueDescriptionHint =>
      'Describe why this item failed inspection...';

  @override
  String get markForReview => 'Mark issue for review';

  @override
  String get totalChecks => 'Total Checks';

  @override
  String get missingMaterials => 'Missing Materials';

  @override
  String get workflowStepInspection => 'Step 2 of 5';

  @override
  String get customerNameLabel => 'Customer Name';

  @override
  String get installationTypeLabel => 'Installation Type';

  @override
  String get siteAddressLabel => 'Site Address';

  @override
  String get inspectionStatusLabel => 'Inspection Status';

  @override
  String get validationFailedMessage =>
      'Cannot continue: Critical checks failed or required items are incomplete.';

  @override
  String get installationTitle => 'Installation Execution';

  @override
  String get installationSubtitle =>
      'Installation Execution Module Placeholder';

  @override
  String get continueToInstallation => 'Continue to Installation';

  @override
  String get installationWorkTitle => 'Installation Work';

  @override
  String get jobSummaryTitle => 'Job Summary';

  @override
  String get scheduledTimeLabel => 'Scheduled Time';

  @override
  String get estimatedDurationLabel => 'Estimated Duration';

  @override
  String get locationLabel => 'Location';

  @override
  String get installationProgressTitle => 'Installation Progress';

  @override
  String get overallProgress => 'Overall Progress';

  @override
  String get currentStageLabel => 'Current Stage';

  @override
  String get stagePreparation => 'Preparation';

  @override
  String get stageConfiguration => 'Configuration';

  @override
  String get stageReadyForCompletion => 'Ready for Completion';

  @override
  String get workTimerTitle => 'Work Timer';

  @override
  String get taskStatusPending => 'Pending';

  @override
  String get taskStatusInProgress => 'In Progress';

  @override
  String get taskStatusCompleted => 'Completed';

  @override
  String get taskStatusBlocked => 'Blocked';

  @override
  String get installationTasksTitle => 'Installation Tasks';

  @override
  String get materialsUsedTitle => 'Materials Used';

  @override
  String get materialUsedMark => 'Used';

  @override
  String get saveProgressButton => 'Save Progress';

  @override
  String get continueToAfterPhotos => 'Continue to After Photos';

  @override
  String get installationValidationFailed =>
      'Cannot continue: All required installation tasks must be completed.';

  @override
  String get afterPhotosTitle => 'After Photos';

  @override
  String get afterPhotosSubtitle =>
      'After Installation Photos Module Placeholder';

  @override
  String get afterInstallationTitle => 'After Installation Photos';

  @override
  String get completedStagesLabel => 'Completed Stages';

  @override
  String get photoRequirementsTitle => 'Photo Requirements';

  @override
  String photoCountLabel(int captured, int required) {
    return 'Captured $captured / Required $required';
  }

  @override
  String get completionNotesTitle => 'Completion Notes';

  @override
  String get completionNotesHint =>
      'Enter a summary describing the completed installation work...';

  @override
  String get continueToCompletion => 'Continue to Completion';

  @override
  String get afterPhotosValidationFailed =>
      'Cannot continue: Please capture all required photos and enter completion notes.';

  @override
  String get compareBeforeAfter => 'Before → After';

  @override
  String get beforePhotoLabel => 'Before Photo';

  @override
  String get afterPhotoLabel => 'After Photo';

  @override
  String get completionTitle => 'Work Completion';

  @override
  String get completionSubtitle =>
      'Work Completion & Customer Sign-off Module Placeholder';

  @override
  String get completeInstallationTitle => 'Complete Installation';

  @override
  String get completionHeaderStatus => 'Status';

  @override
  String get completionSummaryTitle => 'Completion Summary';

  @override
  String get workDurationLabel => 'Total Work Duration';

  @override
  String get verificationChecklistTitle =>
      'Installation Verification Checklist';

  @override
  String get verificationChecklistSubtitle =>
      'All required items must be verified prior to technician submission.';

  @override
  String get checklistItemInstallationCompleted => 'Installation Completed';

  @override
  String get checklistItemEquipmentTested => 'Equipment Tested';

  @override
  String get checklistItemCameraFeedsVerified => 'Camera Feeds Verified';

  @override
  String get checklistItemRecordingVerified => 'Recording Verified';

  @override
  String get checklistItemNetworkChecked => 'Network Checked';

  @override
  String get checklistItemSiteCleaned => 'Site Cleaned';

  @override
  String get checklistItemCustomerHandoverCompleted =>
      'Customer Handover Completed';

  @override
  String get itemCompleted => 'Completed';

  @override
  String get itemNotCompleted => 'Not Completed';

  @override
  String get finalNotesTitle => 'Final Notes';

  @override
  String get completionSummaryInputLabel => 'Completion Summary *';

  @override
  String get completionSummaryInputHint =>
      'Provide a summary of the completed installation work...';

  @override
  String get issuesEncounteredLabel => 'Issues Encountered';

  @override
  String get issuesEncounteredHint =>
      'List any challenges or anomalies encountered during installation...';

  @override
  String get additionalNotesLabel => 'Additional Notes';

  @override
  String get additionalNotesHint =>
      'Any special instructions or observations...';

  @override
  String get recommendedFollowUpLabel => 'Recommended Follow-up';

  @override
  String get recommendedFollowUpHint =>
      'Recommended maintenance or future upgrades...';

  @override
  String get customerHandoverTitle => 'Customer Handover';

  @override
  String get handoverStatusLabel => 'Handover Status';

  @override
  String get handoverCompleted => 'Completed';

  @override
  String get handoverPending => 'Pending';

  @override
  String get handoverCustomerAbsent => 'Customer Absent';

  @override
  String get customerRemarksLabel => 'Customer Remarks';

  @override
  String get customerRemarksHint =>
      'Enter feedback or comments from the customer...';

  @override
  String get finalReviewTitle => 'Final Installation Review';

  @override
  String get reviewBeforePhotos => 'Before Photos';

  @override
  String get reviewAfterPhotos => 'After Photos';

  @override
  String get reviewCompletedTasks => 'Completed Tasks';

  @override
  String get reviewInspectionResult => 'Inspection Result';

  @override
  String get reviewMaterialsUsed => 'Materials Used';

  @override
  String get reviewTechnicianNotes => 'Technician Notes';

  @override
  String get submitForVerificationButton => 'Submit for Verification';

  @override
  String get submitConfirmationTitle => 'Submit Installation?';

  @override
  String get submitConfirmationMessage =>
      'Are you sure you want to submit this installation for Admin Verification? Once submitted, the job status will change to Pending Verification.';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get confirmSubmitButton => 'Confirm & Submit';

  @override
  String get submissionSuccessTitle => 'Submission Received!';

  @override
  String get submissionSuccessMessage =>
      'The installation has been successfully submitted for Admin Verification.';

  @override
  String get submissionTimestampLabel => 'Submitted At';

  @override
  String get statusPendingVerification => 'Pending Verification';

  @override
  String get backToWorkButton => 'Back to Work';

  @override
  String get viewJobButton => 'View Job Details';

  @override
  String get validationChecklistError =>
      'All required checklist items must be completed before submission.';

  @override
  String get validationAfterPhotosError =>
      'At least 1 after photo must be captured before submission.';

  @override
  String get validationNotesError =>
      'Completion summary is required before submission.';

  @override
  String get orderIdLabel => 'Order ID';

  @override
  String get completedTasksLabel => 'Completed Tasks';

  @override
  String get checklistItemInstallationCompletedDesc =>
      'All physical components and mounting structures installed';

  @override
  String get checklistItemEquipmentTestedDesc =>
      'Power and functionality verified for all devices';

  @override
  String get checklistItemCameraFeedsVerifiedDesc =>
      'Camera angles, focus, and live feed validated';

  @override
  String get checklistItemRecordingVerifiedDesc =>
      'NVR/DVR recording schedule and playback confirmed';

  @override
  String get checklistItemNetworkCheckedDesc =>
      'Router connection, IP configuration, and remote access active';

  @override
  String get checklistItemSiteCleanedDesc =>
      'Debris removed and site restored to clean condition';

  @override
  String get checklistItemCustomerHandoverCompletedDesc =>
      'System operation demonstrated to customer';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllAsRead => 'Mark All as Read';

  @override
  String get filterUnread => 'Unread';

  @override
  String get filterJobs => 'Jobs';

  @override
  String get filterSystem => 'System';

  @override
  String get noNotificationsTitle => 'No notifications';

  @override
  String get noNotificationsMessage =>
      'You\'re all caught up! New notifications will appear here.';

  @override
  String get notificationTypeNewJob => 'New Job';

  @override
  String get notificationTypeJobAssignment => 'Job Assignment';

  @override
  String get notificationTypeJobUpdate => 'Job Update';

  @override
  String get notificationTypeScheduleUpdate => 'Schedule Update';

  @override
  String get notificationTypeDailyReport => 'Daily Report';

  @override
  String get notificationTypeAdminMessage => 'Admin Message';

  @override
  String get notificationTypeVerificationUpdate => 'Verification Update';

  @override
  String get notificationTypeSystemNotification => 'System Notification';

  @override
  String get markAsReadAction => 'Mark as Read';

  @override
  String get deleteNotificationAction => 'Delete';

  @override
  String get openNotificationAction => 'Open Details';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String hoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String daysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get profileTitle => 'Technician Profile';

  @override
  String get personalInfoSection => 'Personal Information';

  @override
  String get professionalInfoSection => 'Professional Information';

  @override
  String get workSummarySection => 'Work Performance Summary';

  @override
  String get settingsSection => 'Settings & Preferences';

  @override
  String get appInfoSection => 'App Information';

  @override
  String get assignedServiceAreaLabel => 'Assigned Service Area';

  @override
  String get skillsLabel => 'Skills & Technical Expertise';

  @override
  String get certificationsLabel => 'Certifications & Training';

  @override
  String get experienceLabel => 'Experience Level';

  @override
  String get workloadStatusLabel => 'Current Workload Status';

  @override
  String get totalJobsLabel => 'Total Jobs';

  @override
  String get completedJobsLabel => 'Completed';

  @override
  String get pendingJobsLabel => 'Pending';

  @override
  String get completionRateLabel => 'Completion Rate';

  @override
  String get averageRatingLabel => 'Average Rating';

  @override
  String get pushNotificationsToggle => 'Push & Activity Notifications';

  @override
  String get pushNotificationsSubtitle =>
      'Receive instant updates for job assignments and updates';

  @override
  String get languageSettingLabel => 'App Language';

  @override
  String get themeSettingLabel => 'Appearance / Theme';

  @override
  String get appVersionLabel => 'App Version';

  @override
  String get privacyPolicyButton => 'Privacy Policy';

  @override
  String get termsConditionsButton => 'Terms & Conditions';

  @override
  String get logoutButton => 'Log Out';

  @override
  String get logoutConfirmationTitle => 'Log Out of SK Tech?';

  @override
  String get logoutConfirmationMessage =>
      'Are you sure you want to log out? You will need to log back in with your employee ID and password.';

  @override
  String get offlineStatus => 'Offline / Away';

  @override
  String get privacyPolicyContent =>
      'SK Technology Technician Mobile App Privacy Policy...\n\nYour location data, service reports, and photo uploads are handled securely in compliance with enterprise data privacy standards.';

  @override
  String get termsConditionsContent =>
      'SK Technology Technician Mobile App Terms & Conditions...\n\nUse of this application is authorized strictly for SK Technology certified service engineers, technicians, and partners.';
}
