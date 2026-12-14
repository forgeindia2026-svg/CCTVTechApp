import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'SK Tech'**
  String get appTitle;

  /// Title displayed on the splash screen
  ///
  /// In en, this message translates to:
  /// **'SK Technology'**
  String get splashTitle;

  /// Subtitle displayed on the splash screen
  ///
  /// In en, this message translates to:
  /// **'Technician Mobile Portal'**
  String get splashSubtitle;

  /// Title for placeholder screens
  ///
  /// In en, this message translates to:
  /// **'Feature Placeholder'**
  String get placeholderScreenTitle;

  /// Message for placeholder screens
  ///
  /// In en, this message translates to:
  /// **'This module is under foundation setup.'**
  String get placeholderScreenMessage;

  /// Network error message
  ///
  /// In en, this message translates to:
  /// **'A network error occurred. Please check your connectivity.'**
  String get errorNetwork;

  /// Server error message
  ///
  /// In en, this message translates to:
  /// **'Server error occurred. Please try again later.'**
  String get errorServer;

  /// Unauthorized error message
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get errorUnauthorized;

  /// Unknown error message
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get errorUnknown;

  /// Retry button text
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Login screen heading
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// Login screen subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your field technician portal'**
  String get loginSubtitle;

  /// Label for Employee ID or Email field
  ///
  /// In en, this message translates to:
  /// **'Employee ID or Email'**
  String get employeeIdLabel;

  /// Hint for Employee ID field
  ///
  /// In en, this message translates to:
  /// **'Enter your Employee ID (e.g. TECH-24058)'**
  String get employeeIdHint;

  /// Label for Password field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Hint for Password field
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// Remember me checkbox text
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// Forgot password button label
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginButton;

  /// Support text on login screen
  ///
  /// In en, this message translates to:
  /// **'Need assistance? Contact SK Support Team'**
  String get supportText;

  /// Title for demo credentials box on login screen
  ///
  /// In en, this message translates to:
  /// **'Demo Credentials (Tap to fill)'**
  String get demoCredentialsTitle;

  /// Forgot password screen title
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get forgotPasswordTitle;

  /// Forgot password subtitle
  ///
  /// In en, this message translates to:
  /// **'Enter your registered Employee ID or email to receive reset instructions.'**
  String get forgotPasswordSubtitle;

  /// Send reset link button
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// Back to login button
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get backToLogin;

  /// Reset password success title
  ///
  /// In en, this message translates to:
  /// **'Instructions Sent'**
  String get resetSuccessTitle;

  /// Reset password success message
  ///
  /// In en, this message translates to:
  /// **'Password reset instructions have been sent to your account email.'**
  String get resetSuccessMessage;

  /// Validation error for employee ID
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid Employee ID or Email'**
  String get invalidEmployeeId;

  /// Validation error for password
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get invalidPassword;

  /// Error for failed login
  ///
  /// In en, this message translates to:
  /// **'Invalid Employee ID or password'**
  String get invalidCredentials;

  /// Morning greeting
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get greetingMorning;

  /// Status text for online
  ///
  /// In en, this message translates to:
  /// **'Online / Active'**
  String get onlineStatus;

  /// Dashboard overview section heading
  ///
  /// In en, this message translates to:
  /// **'Today\'s Overview'**
  String get todaysOverview;

  /// Assigned jobs KPI label
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get kpiAssigned;

  /// In Progress jobs KPI label
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get kpiInProgress;

  /// Completed jobs KPI label
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get kpiCompleted;

  /// Pending jobs KPI label
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get kpiPending;

  /// Active job section title
  ///
  /// In en, this message translates to:
  /// **'Active Job'**
  String get activeJob;

  /// Continue work button text
  ///
  /// In en, this message translates to:
  /// **'Continue Work'**
  String get continueWork;

  /// View details button text
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// Estimated remaining time label
  ///
  /// In en, this message translates to:
  /// **'Est. Remaining:'**
  String get estimatedTime;

  /// Schedule section heading
  ///
  /// In en, this message translates to:
  /// **'Today\'s Schedule'**
  String get todaysSchedule;

  /// Quick actions section heading
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// Scan equipment action label
  ///
  /// In en, this message translates to:
  /// **'Scan Equipment'**
  String get scanEquipment;

  /// Daily report action label
  ///
  /// In en, this message translates to:
  /// **'Daily Report'**
  String get dailyReport;

  /// Upload photos action label
  ///
  /// In en, this message translates to:
  /// **'Upload Photos'**
  String get uploadPhotos;

  /// Contact admin action label
  ///
  /// In en, this message translates to:
  /// **'Contact Admin'**
  String get contactAdmin;

  /// Performance summary section heading
  ///
  /// In en, this message translates to:
  /// **'Performance Summary'**
  String get performanceSummary;

  /// Completion rate label
  ///
  /// In en, this message translates to:
  /// **'Completion Rate'**
  String get completionRate;

  /// Average rating label
  ///
  /// In en, this message translates to:
  /// **'Average Rating'**
  String get avgRating;

  /// Hours worked label
  ///
  /// In en, this message translates to:
  /// **'Hours Worked'**
  String get hoursWorked;

  /// Bottom nav home label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom nav orders label
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// Bottom nav work label
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get navWork;

  /// Bottom nav reports label
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// Bottom nav profile label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Title for Orders screen
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrdersTitle;

  /// Orders search bar hint
  ///
  /// In en, this message translates to:
  /// **'Search Order ID, Customer, Title...'**
  String get searchHint;

  /// Filter tab label for All notifications
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Filter tab for assigned orders
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get filterAssigned;

  /// Filter tab for accepted orders
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get filterAccepted;

  /// Filter tab for in progress orders
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get filterInProgress;

  /// Filter tab for pending orders
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get filterPending;

  /// Filter tab for completed orders
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get filterCompleted;

  /// Empty state title for orders
  ///
  /// In en, this message translates to:
  /// **'No Orders Found'**
  String get noOrdersFound;

  /// Empty state message for orders
  ///
  /// In en, this message translates to:
  /// **'No service orders match your current filter or search criteria.'**
  String get noOrdersMessage;

  /// High priority chip label
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// Medium priority chip label
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// Low priority chip label
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// Title for order details screen
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetailsTitle;

  /// Customer details card title
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get customerDetails;

  /// Location card title
  ///
  /// In en, this message translates to:
  /// **'Installation Location'**
  String get locationTitle;

  /// Schedule details title
  ///
  /// In en, this message translates to:
  /// **'Schedule Details'**
  String get scheduleDetails;

  /// Equipment details title
  ///
  /// In en, this message translates to:
  /// **'Equipment / Installation'**
  String get equipmentDetails;

  /// Progress stepper title
  ///
  /// In en, this message translates to:
  /// **'Installation Progress'**
  String get installationProgress;

  /// Notes card title
  ///
  /// In en, this message translates to:
  /// **'Notes & Instructions'**
  String get notesTitle;

  /// Customer notes label
  ///
  /// In en, this message translates to:
  /// **'Customer Notes'**
  String get customerNotes;

  /// Admin instructions label
  ///
  /// In en, this message translates to:
  /// **'Admin Instructions'**
  String get adminInstructions;

  /// Start work primary button
  ///
  /// In en, this message translates to:
  /// **'Start Work'**
  String get actionStartWork;

  /// Pause work button
  ///
  /// In en, this message translates to:
  /// **'Pause Work'**
  String get actionPauseWork;

  /// Resume work button
  ///
  /// In en, this message translates to:
  /// **'Resume Work'**
  String get actionResumeWork;

  /// Navigate secondary button
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get actionNavigate;

  /// Call action button
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get actionCall;

  /// Message action button
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get actionMessage;

  /// Title when requested order is invalid or missing
  ///
  /// In en, this message translates to:
  /// **'Order Not Found'**
  String get orderNotFoundTitle;

  /// Message when requested order is invalid or missing
  ///
  /// In en, this message translates to:
  /// **'The requested service order details could not be located.'**
  String get orderNotFoundMessage;

  /// Title for Work Progress screen
  ///
  /// In en, this message translates to:
  /// **'Work Progress'**
  String get workProgressTitle;

  /// Title for Work Summary section
  ///
  /// In en, this message translates to:
  /// **'Work Summary'**
  String get workSummaryTitle;

  /// Title for Vertical Stepper section
  ///
  /// In en, this message translates to:
  /// **'Installation Stages'**
  String get installationStagesTitle;

  /// Stage 1 title
  ///
  /// In en, this message translates to:
  /// **'Before Installation'**
  String get stageBeforeInstallation;

  /// Stage 2 title
  ///
  /// In en, this message translates to:
  /// **'Inspection'**
  String get stageInspection;

  /// Stage 3 title
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get stageInstallation;

  /// Stage 4 title
  ///
  /// In en, this message translates to:
  /// **'Testing'**
  String get stageTesting;

  /// Stage 5 title
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get stageCompletion;

  /// Action card for before photos
  ///
  /// In en, this message translates to:
  /// **'Before Photos'**
  String get actionBeforePhotos;

  /// Action card for adding note
  ///
  /// In en, this message translates to:
  /// **'Add Note'**
  String get actionAddNote;

  /// Work notes text field label
  ///
  /// In en, this message translates to:
  /// **'Technician Work Notes'**
  String get workNotesLabel;

  /// Work notes text field hint
  ///
  /// In en, this message translates to:
  /// **'Enter progress updates, cable length used, or field notes...'**
  String get workNotesHint;

  /// Label for start time
  ///
  /// In en, this message translates to:
  /// **'Start Time'**
  String get startTime;

  /// Label for elapsed time
  ///
  /// In en, this message translates to:
  /// **'Elapsed Time'**
  String get elapsedTime;

  /// Label for current stage
  ///
  /// In en, this message translates to:
  /// **'Current Stage'**
  String get currentStage;

  /// Work status Not Started
  ///
  /// In en, this message translates to:
  /// **'Not Started'**
  String get statusNotStarted;

  /// Work status Paused
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// Title for Before Installation Photos screen
  ///
  /// In en, this message translates to:
  /// **'Before Installation Photos'**
  String get beforePhotosTitle;

  /// Instructions for capturing before photos
  ///
  /// In en, this message translates to:
  /// **'Please capture photos of the existing site and equipment conditions prior to beginning installation work.'**
  String get beforePhotosInstruction;

  /// Capture area: Site Overview
  ///
  /// In en, this message translates to:
  /// **'Site Overview'**
  String get areaSiteOverview;

  /// Capture area: Existing Equipment
  ///
  /// In en, this message translates to:
  /// **'Existing Equipment'**
  String get areaExistingEquipment;

  /// Capture area: Installation Area
  ///
  /// In en, this message translates to:
  /// **'Installation Area'**
  String get areaInstallationArea;

  /// Capture area: Wiring / Connection Area
  ///
  /// In en, this message translates to:
  /// **'Wiring / Connection Area'**
  String get areaWiringConnection;

  /// Camera capture button text
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// Gallery selection button text
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// Retake photo button text
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retakePhoto;

  /// Delete photo button text
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deletePhoto;

  /// Continue to inspection submit button
  ///
  /// In en, this message translates to:
  /// **'Continue to Inspection'**
  String get continueToInspection;

  /// Photo count indicator
  ///
  /// In en, this message translates to:
  /// **'Captured {current} / Required {total}'**
  String photosCapturedCount(int current, int total);

  /// Camera permission denied message
  ///
  /// In en, this message translates to:
  /// **'Camera permission was denied. Please grant permission in device settings.'**
  String get cameraPermissionDenied;

  /// Daily Reports title
  ///
  /// In en, this message translates to:
  /// **'Daily Reports'**
  String get dailyReportsTitle;

  /// Add Report action button
  ///
  /// In en, this message translates to:
  /// **'Add Report'**
  String get addReport;

  /// Today's report card heading
  ///
  /// In en, this message translates to:
  /// **'Today\'s Report Status'**
  String get todaysReportTitle;

  /// Report status Not Submitted
  ///
  /// In en, this message translates to:
  /// **'Not Submitted'**
  String get reportStatusNotSubmitted;

  /// Report status Draft
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get reportStatusDraft;

  /// Report status Submitted
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get reportStatusSubmitted;

  /// Submit Daily Report button text
  ///
  /// In en, this message translates to:
  /// **'Submit Daily Report'**
  String get submitDailyReport;

  /// Report History section heading
  ///
  /// In en, this message translates to:
  /// **'Report History'**
  String get reportHistoryTitle;

  /// Empty state title when no active job is assigned
  ///
  /// In en, this message translates to:
  /// **'No Active Job'**
  String get noActiveJobTitle;

  /// Empty state message when no active job is assigned
  ///
  /// In en, this message translates to:
  /// **'You currently have no active work assigned. Check back later or review your assigned orders.'**
  String get noActiveJobMessage;

  /// Active Work section heading
  ///
  /// In en, this message translates to:
  /// **'Active Work'**
  String get activeWorkTitle;

  /// Title for Site Inspection screen
  ///
  /// In en, this message translates to:
  /// **'Site Inspection'**
  String get siteInspectionTitle;

  /// Site Information section title
  ///
  /// In en, this message translates to:
  /// **'Site Information'**
  String get siteInfoTitle;

  /// Installation Checklist section title
  ///
  /// In en, this message translates to:
  /// **'Installation Checklist'**
  String get installationChecklistTitle;

  /// Issue reporting details section title
  ///
  /// In en, this message translates to:
  /// **'Issue Details'**
  String get issueReportingTitle;

  /// Materials check section title
  ///
  /// In en, this message translates to:
  /// **'Required Materials Check'**
  String get materialsCheckTitle;

  /// Inspection summary section title
  ///
  /// In en, this message translates to:
  /// **'Inspection Summary'**
  String get inspectionSummaryTitle;

  /// Inspection overall result status ready
  ///
  /// In en, this message translates to:
  /// **'Ready for Installation'**
  String get readyForInstallation;

  /// Inspection overall result status issues
  ///
  /// In en, this message translates to:
  /// **'Issues Require Attention'**
  String get issuesRequireAttention;

  /// Checklist status Pending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// Checklist status Passed
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get statusPassed;

  /// Checklist status Failed
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// Checklist status Not Applicable
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get statusNotApplicable;

  /// Material status Available
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statusAvailable;

  /// Material status Missing
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get statusMissing;

  /// Label for issue description input
  ///
  /// In en, this message translates to:
  /// **'Issue Description'**
  String get issueDescriptionLabel;

  /// Hint for issue description input
  ///
  /// In en, this message translates to:
  /// **'Describe why this item failed inspection...'**
  String get issueDescriptionHint;

  /// Checkbox for marking issue for review
  ///
  /// In en, this message translates to:
  /// **'Mark issue for review'**
  String get markForReview;

  /// Summary label total checks
  ///
  /// In en, this message translates to:
  /// **'Total Checks'**
  String get totalChecks;

  /// Summary label missing materials
  ///
  /// In en, this message translates to:
  /// **'Missing Materials'**
  String get missingMaterials;

  /// Workflow step indicator for inspection
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 5'**
  String get workflowStepInspection;

  /// Label for Customer Name
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get customerNameLabel;

  /// Label for Installation Type
  ///
  /// In en, this message translates to:
  /// **'Installation Type'**
  String get installationTypeLabel;

  /// Label for Site Address
  ///
  /// In en, this message translates to:
  /// **'Site Address'**
  String get siteAddressLabel;

  /// Label for Inspection Status
  ///
  /// In en, this message translates to:
  /// **'Inspection Status'**
  String get inspectionStatusLabel;

  /// Validation message when inspection checks fail
  ///
  /// In en, this message translates to:
  /// **'Cannot continue: Critical checks failed or required items are incomplete.'**
  String get validationFailedMessage;

  /// Title for installation execution module
  ///
  /// In en, this message translates to:
  /// **'Installation Execution'**
  String get installationTitle;

  /// Subtitle for installation execution module placeholder
  ///
  /// In en, this message translates to:
  /// **'Installation Execution Module Placeholder'**
  String get installationSubtitle;

  /// Primary action button to continue to installation
  ///
  /// In en, this message translates to:
  /// **'Continue to Installation'**
  String get continueToInstallation;

  /// Title for active installation work execution screen
  ///
  /// In en, this message translates to:
  /// **'Installation Work'**
  String get installationWorkTitle;

  /// Section header for Job Summary
  ///
  /// In en, this message translates to:
  /// **'Job Summary'**
  String get jobSummaryTitle;

  /// Label for Scheduled Time
  ///
  /// In en, this message translates to:
  /// **'Scheduled Time'**
  String get scheduledTimeLabel;

  /// Label for Estimated Duration
  ///
  /// In en, this message translates to:
  /// **'Estimated Duration'**
  String get estimatedDurationLabel;

  /// Label for Location
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// Title for installation progress section
  ///
  /// In en, this message translates to:
  /// **'Installation Progress'**
  String get installationProgressTitle;

  /// Label for overall progress percentage
  ///
  /// In en, this message translates to:
  /// **'Overall Progress'**
  String get overallProgress;

  /// Label for current stage
  ///
  /// In en, this message translates to:
  /// **'Current Stage'**
  String get currentStageLabel;

  /// Stage: Preparation
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get stagePreparation;

  /// Stage: Configuration
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get stageConfiguration;

  /// Stage: Ready for Completion
  ///
  /// In en, this message translates to:
  /// **'Ready for Completion'**
  String get stageReadyForCompletion;

  /// Title for work execution timer card
  ///
  /// In en, this message translates to:
  /// **'Work Timer'**
  String get workTimerTitle;

  /// Task status Pending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get taskStatusPending;

  /// Task status In Progress
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get taskStatusInProgress;

  /// Task status Completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskStatusCompleted;

  /// Task status Blocked
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get taskStatusBlocked;

  /// Title for installation tasks section
  ///
  /// In en, this message translates to:
  /// **'Installation Tasks'**
  String get installationTasksTitle;

  /// Title for materials used section
  ///
  /// In en, this message translates to:
  /// **'Materials Used'**
  String get materialsUsedTitle;

  /// Status text for used material
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get materialUsedMark;

  /// Button to save installation progress update
  ///
  /// In en, this message translates to:
  /// **'Save Progress'**
  String get saveProgressButton;

  /// Primary button text to continue to after photos
  ///
  /// In en, this message translates to:
  /// **'Continue to After Photos'**
  String get continueToAfterPhotos;

  /// Validation error message when trying to proceed with incomplete tasks
  ///
  /// In en, this message translates to:
  /// **'Cannot continue: All required installation tasks must be completed.'**
  String get installationValidationFailed;

  /// Title for After Photos module
  ///
  /// In en, this message translates to:
  /// **'After Photos'**
  String get afterPhotosTitle;

  /// Subtitle for after photos placeholder
  ///
  /// In en, this message translates to:
  /// **'After Installation Photos Module Placeholder'**
  String get afterPhotosSubtitle;

  /// Title for after installation photos screen
  ///
  /// In en, this message translates to:
  /// **'After Installation Photos'**
  String get afterInstallationTitle;

  /// Label for completed installation stages
  ///
  /// In en, this message translates to:
  /// **'Completed Stages'**
  String get completedStagesLabel;

  /// Title for photo requirements section
  ///
  /// In en, this message translates to:
  /// **'Photo Requirements'**
  String get photoRequirementsTitle;

  /// Progress text for photo captures
  ///
  /// In en, this message translates to:
  /// **'Captured {captured} / Required {required}'**
  String photoCountLabel(int captured, int required);

  /// Title for completion notes section
  ///
  /// In en, this message translates to:
  /// **'Completion Notes'**
  String get completionNotesTitle;

  /// Hint text for completion notes input
  ///
  /// In en, this message translates to:
  /// **'Enter a summary describing the completed installation work...'**
  String get completionNotesHint;

  /// Primary button action to continue to completion
  ///
  /// In en, this message translates to:
  /// **'Continue to Completion'**
  String get continueToCompletion;

  /// Validation error message when required photos or notes are missing
  ///
  /// In en, this message translates to:
  /// **'Cannot continue: Please capture all required photos and enter completion notes.'**
  String get afterPhotosValidationFailed;

  /// Button text to view Before vs After photo comparison
  ///
  /// In en, this message translates to:
  /// **'Before → After'**
  String get compareBeforeAfter;

  /// Label for before installation photo
  ///
  /// In en, this message translates to:
  /// **'Before Photo'**
  String get beforePhotoLabel;

  /// Label for after installation photo
  ///
  /// In en, this message translates to:
  /// **'After Photo'**
  String get afterPhotoLabel;

  /// Title for work completion placeholder module
  ///
  /// In en, this message translates to:
  /// **'Work Completion'**
  String get completionTitle;

  /// Subtitle for work completion placeholder
  ///
  /// In en, this message translates to:
  /// **'Work Completion & Customer Sign-off Module Placeholder'**
  String get completionSubtitle;

  /// Title for complete installation header
  ///
  /// In en, this message translates to:
  /// **'Complete Installation'**
  String get completeInstallationTitle;

  /// Status label in completion header
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get completionHeaderStatus;

  /// Title for completion summary card
  ///
  /// In en, this message translates to:
  /// **'Completion Summary'**
  String get completionSummaryTitle;

  /// Label for work duration
  ///
  /// In en, this message translates to:
  /// **'Total Work Duration'**
  String get workDurationLabel;

  /// Title for installation verification checklist
  ///
  /// In en, this message translates to:
  /// **'Installation Verification Checklist'**
  String get verificationChecklistTitle;

  /// Subtitle for verification checklist
  ///
  /// In en, this message translates to:
  /// **'All required items must be verified prior to technician submission.'**
  String get verificationChecklistSubtitle;

  /// Checklist item title: Installation Completed
  ///
  /// In en, this message translates to:
  /// **'Installation Completed'**
  String get checklistItemInstallationCompleted;

  /// Checklist item title: Equipment Tested
  ///
  /// In en, this message translates to:
  /// **'Equipment Tested'**
  String get checklistItemEquipmentTested;

  /// Checklist item title: Camera Feeds Verified
  ///
  /// In en, this message translates to:
  /// **'Camera Feeds Verified'**
  String get checklistItemCameraFeedsVerified;

  /// Checklist item title: Recording Verified
  ///
  /// In en, this message translates to:
  /// **'Recording Verified'**
  String get checklistItemRecordingVerified;

  /// Checklist item title: Network Checked
  ///
  /// In en, this message translates to:
  /// **'Network Checked'**
  String get checklistItemNetworkChecked;

  /// Checklist item title: Site Cleaned
  ///
  /// In en, this message translates to:
  /// **'Site Cleaned'**
  String get checklistItemSiteCleaned;

  /// Checklist item title: Customer Handover Completed
  ///
  /// In en, this message translates to:
  /// **'Customer Handover Completed'**
  String get checklistItemCustomerHandoverCompleted;

  /// Badge/Status label: Completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get itemCompleted;

  /// Badge/Status label: Not Completed
  ///
  /// In en, this message translates to:
  /// **'Not Completed'**
  String get itemNotCompleted;

  /// Title for final notes section
  ///
  /// In en, this message translates to:
  /// **'Final Notes'**
  String get finalNotesTitle;

  /// Label for completion summary input
  ///
  /// In en, this message translates to:
  /// **'Completion Summary *'**
  String get completionSummaryInputLabel;

  /// Hint for completion summary input
  ///
  /// In en, this message translates to:
  /// **'Provide a summary of the completed installation work...'**
  String get completionSummaryInputHint;

  /// Label for issues encountered input
  ///
  /// In en, this message translates to:
  /// **'Issues Encountered'**
  String get issuesEncounteredLabel;

  /// Hint for issues encountered input
  ///
  /// In en, this message translates to:
  /// **'List any challenges or anomalies encountered during installation...'**
  String get issuesEncounteredHint;

  /// Label for additional notes input
  ///
  /// In en, this message translates to:
  /// **'Additional Notes'**
  String get additionalNotesLabel;

  /// Hint for additional notes input
  ///
  /// In en, this message translates to:
  /// **'Any special instructions or observations...'**
  String get additionalNotesHint;

  /// Label for recommended follow-up input
  ///
  /// In en, this message translates to:
  /// **'Recommended Follow-up'**
  String get recommendedFollowUpLabel;

  /// Hint for recommended follow-up input
  ///
  /// In en, this message translates to:
  /// **'Recommended maintenance or future upgrades...'**
  String get recommendedFollowUpHint;

  /// Title for customer handover section
  ///
  /// In en, this message translates to:
  /// **'Customer Handover'**
  String get customerHandoverTitle;

  /// Label for handover status selection
  ///
  /// In en, this message translates to:
  /// **'Handover Status'**
  String get handoverStatusLabel;

  /// Handover status: Completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get handoverCompleted;

  /// Handover status: Pending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get handoverPending;

  /// Handover status: Customer Absent
  ///
  /// In en, this message translates to:
  /// **'Customer Absent'**
  String get handoverCustomerAbsent;

  /// Label for customer remarks field
  ///
  /// In en, this message translates to:
  /// **'Customer Remarks'**
  String get customerRemarksLabel;

  /// Hint for customer remarks field
  ///
  /// In en, this message translates to:
  /// **'Enter feedback or comments from the customer...'**
  String get customerRemarksHint;

  /// Title for final review section
  ///
  /// In en, this message translates to:
  /// **'Final Installation Review'**
  String get finalReviewTitle;

  /// Label for before photos count in final review
  ///
  /// In en, this message translates to:
  /// **'Before Photos'**
  String get reviewBeforePhotos;

  /// Label for after photos count in final review
  ///
  /// In en, this message translates to:
  /// **'After Photos'**
  String get reviewAfterPhotos;

  /// Label for completed tasks in final review
  ///
  /// In en, this message translates to:
  /// **'Completed Tasks'**
  String get reviewCompletedTasks;

  /// Label for inspection result in final review
  ///
  /// In en, this message translates to:
  /// **'Inspection Result'**
  String get reviewInspectionResult;

  /// Label for materials used in final review
  ///
  /// In en, this message translates to:
  /// **'Materials Used'**
  String get reviewMaterialsUsed;

  /// Label for technician notes in final review
  ///
  /// In en, this message translates to:
  /// **'Technician Notes'**
  String get reviewTechnicianNotes;

  /// Action button text to submit completion for verification
  ///
  /// In en, this message translates to:
  /// **'Submit for Verification'**
  String get submitForVerificationButton;

  /// Title for submission confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Submit Installation?'**
  String get submitConfirmationTitle;

  /// Message for submission confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to submit this installation for Admin Verification? Once submitted, the job status will change to Pending Verification.'**
  String get submitConfirmationMessage;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// Confirm submit button text
  ///
  /// In en, this message translates to:
  /// **'Confirm & Submit'**
  String get confirmSubmitButton;

  /// Success screen title after submission
  ///
  /// In en, this message translates to:
  /// **'Submission Received!'**
  String get submissionSuccessTitle;

  /// Success screen message after submission
  ///
  /// In en, this message translates to:
  /// **'The installation has been successfully submitted for Admin Verification.'**
  String get submissionSuccessMessage;

  /// Label for submission timestamp
  ///
  /// In en, this message translates to:
  /// **'Submitted At'**
  String get submissionTimestampLabel;

  /// Status text for Pending Verification
  ///
  /// In en, this message translates to:
  /// **'Pending Verification'**
  String get statusPendingVerification;

  /// Button to return to work dashboard
  ///
  /// In en, this message translates to:
  /// **'Back to Work'**
  String get backToWorkButton;

  /// Button to view job details
  ///
  /// In en, this message translates to:
  /// **'View Job Details'**
  String get viewJobButton;

  /// Validation error for incomplete checklist items
  ///
  /// In en, this message translates to:
  /// **'All required checklist items must be completed before submission.'**
  String get validationChecklistError;

  /// Validation error for missing after photos
  ///
  /// In en, this message translates to:
  /// **'At least 1 after photo must be captured before submission.'**
  String get validationAfterPhotosError;

  /// Validation error for missing completion notes
  ///
  /// In en, this message translates to:
  /// **'Completion summary is required before submission.'**
  String get validationNotesError;

  /// Label for Order ID
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get orderIdLabel;

  /// Label for completed tasks
  ///
  /// In en, this message translates to:
  /// **'Completed Tasks'**
  String get completedTasksLabel;

  /// Checklist item desc: Installation Completed
  ///
  /// In en, this message translates to:
  /// **'All physical components and mounting structures installed'**
  String get checklistItemInstallationCompletedDesc;

  /// Checklist item desc: Equipment Tested
  ///
  /// In en, this message translates to:
  /// **'Power and functionality verified for all devices'**
  String get checklistItemEquipmentTestedDesc;

  /// Checklist item desc: Camera Feeds Verified
  ///
  /// In en, this message translates to:
  /// **'Camera angles, focus, and live feed validated'**
  String get checklistItemCameraFeedsVerifiedDesc;

  /// Checklist item desc: Recording Verified
  ///
  /// In en, this message translates to:
  /// **'NVR/DVR recording schedule and playback confirmed'**
  String get checklistItemRecordingVerifiedDesc;

  /// Checklist item desc: Network Checked
  ///
  /// In en, this message translates to:
  /// **'Router connection, IP configuration, and remote access active'**
  String get checklistItemNetworkCheckedDesc;

  /// Checklist item desc: Site Cleaned
  ///
  /// In en, this message translates to:
  /// **'Debris removed and site restored to clean condition'**
  String get checklistItemSiteCleanedDesc;

  /// Checklist item desc: Customer Handover Completed
  ///
  /// In en, this message translates to:
  /// **'System operation demonstrated to customer'**
  String get checklistItemCustomerHandoverCompletedDesc;

  /// Title for Notifications screen
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// Button text to mark all notifications as read
  ///
  /// In en, this message translates to:
  /// **'Mark All as Read'**
  String get markAllAsRead;

  /// Filter tab label for Unread notifications
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get filterUnread;

  /// Filter tab label for Job notifications
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get filterJobs;

  /// Filter tab label for System notifications
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get filterSystem;

  /// Empty state title for notifications
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotificationsTitle;

  /// Empty state subtitle for notifications
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up! New notifications will appear here.'**
  String get noNotificationsMessage;

  /// Label for New Job notification type
  ///
  /// In en, this message translates to:
  /// **'New Job'**
  String get notificationTypeNewJob;

  /// Label for Job Assignment notification type
  ///
  /// In en, this message translates to:
  /// **'Job Assignment'**
  String get notificationTypeJobAssignment;

  /// Label for Job Update notification type
  ///
  /// In en, this message translates to:
  /// **'Job Update'**
  String get notificationTypeJobUpdate;

  /// Label for Schedule Update notification type
  ///
  /// In en, this message translates to:
  /// **'Schedule Update'**
  String get notificationTypeScheduleUpdate;

  /// Label for Daily Report notification type
  ///
  /// In en, this message translates to:
  /// **'Daily Report'**
  String get notificationTypeDailyReport;

  /// Label for Admin Message notification type
  ///
  /// In en, this message translates to:
  /// **'Admin Message'**
  String get notificationTypeAdminMessage;

  /// Label for Verification Update notification type
  ///
  /// In en, this message translates to:
  /// **'Verification Update'**
  String get notificationTypeVerificationUpdate;

  /// Label for System Notification type
  ///
  /// In en, this message translates to:
  /// **'System Notification'**
  String get notificationTypeSystemNotification;

  /// Action label to mark single notification as read
  ///
  /// In en, this message translates to:
  /// **'Mark as Read'**
  String get markAsReadAction;

  /// Action label to delete notification
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteNotificationAction;

  /// Action label to open notification details
  ///
  /// In en, this message translates to:
  /// **'Open Details'**
  String get openNotificationAction;

  /// Timestamp for recent events
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// Timestamp for minutes ago
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String minutesAgo(int count);

  /// Timestamp for hours ago
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String hoursAgo(int count);

  /// Timestamp for days ago
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String daysAgo(int count);

  /// Title for Profile screen
  ///
  /// In en, this message translates to:
  /// **'Technician Profile'**
  String get profileTitle;

  /// Section header for Personal Information
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfoSection;

  /// Section header for Professional Information
  ///
  /// In en, this message translates to:
  /// **'Professional Information'**
  String get professionalInfoSection;

  /// Section header for Work Summary
  ///
  /// In en, this message translates to:
  /// **'Work Performance Summary'**
  String get workSummarySection;

  /// Section header for Settings
  ///
  /// In en, this message translates to:
  /// **'Settings & Preferences'**
  String get settingsSection;

  /// Section header for App Info
  ///
  /// In en, this message translates to:
  /// **'App Information'**
  String get appInfoSection;

  /// Label for assigned service area
  ///
  /// In en, this message translates to:
  /// **'Assigned Service Area'**
  String get assignedServiceAreaLabel;

  /// Label for skills list
  ///
  /// In en, this message translates to:
  /// **'Skills & Technical Expertise'**
  String get skillsLabel;

  /// Label for certifications list
  ///
  /// In en, this message translates to:
  /// **'Certifications & Training'**
  String get certificationsLabel;

  /// Label for experience
  ///
  /// In en, this message translates to:
  /// **'Experience Level'**
  String get experienceLabel;

  /// Label for current workload status
  ///
  /// In en, this message translates to:
  /// **'Current Workload Status'**
  String get workloadStatusLabel;

  /// Label for total jobs count
  ///
  /// In en, this message translates to:
  /// **'Total Jobs'**
  String get totalJobsLabel;

  /// Label for completed jobs count
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedJobsLabel;

  /// Label for pending jobs count
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingJobsLabel;

  /// Label for completion rate percentage
  ///
  /// In en, this message translates to:
  /// **'Completion Rate'**
  String get completionRateLabel;

  /// Label for average technician rating
  ///
  /// In en, this message translates to:
  /// **'Average Rating'**
  String get averageRatingLabel;

  /// Toggle label for push notifications
  ///
  /// In en, this message translates to:
  /// **'Push & Activity Notifications'**
  String get pushNotificationsToggle;

  /// Subtitle for push notifications toggle
  ///
  /// In en, this message translates to:
  /// **'Receive instant updates for job assignments and updates'**
  String get pushNotificationsSubtitle;

  /// Label for language setting
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get languageSettingLabel;

  /// Label for theme setting
  ///
  /// In en, this message translates to:
  /// **'Appearance / Theme'**
  String get themeSettingLabel;

  /// Label for app version
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersionLabel;

  /// Button to view privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyButton;

  /// Button to view terms and conditions
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsConditionsButton;

  /// Button text for logging out
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logoutButton;

  /// Title for logout confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Log Out of SK Tech?'**
  String get logoutConfirmationTitle;

  /// Message for logout confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out? You will need to log back in with your employee ID and password.'**
  String get logoutConfirmationMessage;

  /// Status text for offline
  ///
  /// In en, this message translates to:
  /// **'Offline / Away'**
  String get offlineStatus;

  /// Content body for privacy policy
  ///
  /// In en, this message translates to:
  /// **'SK Technology Technician Mobile App Privacy Policy...\n\nYour location data, service reports, and photo uploads are handled securely in compliance with enterprise data privacy standards.'**
  String get privacyPolicyContent;

  /// Content body for terms and conditions
  ///
  /// In en, this message translates to:
  /// **'SK Technology Technician Mobile App Terms & Conditions...\n\nUse of this application is authorized strictly for SK Technology certified service engineers, technicians, and partners.'**
  String get termsConditionsContent;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
