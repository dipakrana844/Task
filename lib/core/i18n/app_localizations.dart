import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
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
/// import 'i18n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en')
  ];

  /// No description provided for @shared_get_started.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get shared_get_started;

  /// No description provided for @shared_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get shared_retry;

  /// No description provided for @shared_submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get shared_submit;

  /// No description provided for @shared_next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get shared_next;

  /// No description provided for @shared_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get shared_back;

  /// No description provided for @shared_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get shared_cancel;

  /// No description provided for @auth_log_in.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get auth_log_in;

  /// No description provided for @auth_log_in_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and password'**
  String get auth_log_in_subtitle;

  /// No description provided for @auth_email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get auth_email;

  /// No description provided for @auth_email_required.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get auth_email_required;

  /// No description provided for @auth_email_invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get auth_email_invalid;

  /// No description provided for @auth_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get auth_password;

  /// No description provided for @auth_password_required.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get auth_password_required;

  /// No description provided for @auth_password_too_short.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get auth_password_too_short;

  /// No description provided for @auth_remember_me.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get auth_remember_me;

  /// No description provided for @auth_forgot_password.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get auth_forgot_password;

  /// No description provided for @auth_login_button.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get auth_login_button;

  /// No description provided for @auth_dont_have_account.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get auth_dont_have_account;

  /// No description provided for @auth_sign_up.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get auth_sign_up;

  /// No description provided for @auth_create_account.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get auth_create_account;

  /// No description provided for @auth_create_account_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new account to get started.'**
  String get auth_create_account_subtitle;

  /// No description provided for @auth_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get auth_name;

  /// No description provided for @auth_name_required.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get auth_name_required;

  /// No description provided for @auth_confirm_password.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get auth_confirm_password;

  /// No description provided for @auth_confirm_password_required.
  ///
  /// In en, this message translates to:
  /// **'Confirm password is required'**
  String get auth_confirm_password_required;

  /// No description provided for @auth_passwords_do_not_match.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get auth_passwords_do_not_match;

  /// No description provided for @auth_create_account_button.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get auth_create_account_button;

  /// No description provided for @auth_already_have_account.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get auth_already_have_account;

  /// No description provided for @auth_sign_in.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get auth_sign_in;

  /// No description provided for @auth_or_continue_with.
  ///
  /// In en, this message translates to:
  /// **'Or Continue With Account'**
  String get auth_or_continue_with;

  /// No description provided for @auth_forgot_password_title.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get auth_forgot_password_title;

  /// No description provided for @auth_forgot_password_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address to receive a reset link\nand regain access to your account.'**
  String get auth_forgot_password_subtitle;

  /// No description provided for @auth_reset_link_sent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent to your email.'**
  String get auth_reset_link_sent;

  /// No description provided for @dashboard_title.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard_title;

  /// No description provided for @dashboard_program_name.
  ///
  /// In en, this message translates to:
  /// **'12 Week Coaching Program'**
  String get dashboard_program_name;

  /// No description provided for @dashboard_welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get dashboard_welcome;

  /// No description provided for @dashboard_region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get dashboard_region;

  /// No description provided for @dashboard_week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get dashboard_week;

  /// No description provided for @dashboard_due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get dashboard_due;

  /// No description provided for @dashboard_tasks.
  ///
  /// In en, this message translates to:
  /// **'Your Tasks'**
  String get dashboard_tasks;

  /// No description provided for @dashboard_weekly_checkin.
  ///
  /// In en, this message translates to:
  /// **'Weekly Check-in'**
  String get dashboard_weekly_checkin;

  /// No description provided for @dashboard_checkin_pending_desc.
  ///
  /// In en, this message translates to:
  /// **'Complete your check-in for this week.'**
  String get dashboard_checkin_pending_desc;

  /// No description provided for @dashboard_checkin_completed_desc.
  ///
  /// In en, this message translates to:
  /// **'Completed check-in for this week.'**
  String get dashboard_checkin_completed_desc;

  /// No description provided for @dashboard_view_history.
  ///
  /// In en, this message translates to:
  /// **'View Check-in History'**
  String get dashboard_view_history;

  /// No description provided for @dashboard_empty_state.
  ///
  /// In en, this message translates to:
  /// **'No active program found'**
  String get dashboard_empty_state;

  /// No description provided for @dashboard_error_message.
  ///
  /// In en, this message translates to:
  /// **'Failed to load dashboard data'**
  String get dashboard_error_message;

  /// No description provided for @checkin_checkin_title.
  ///
  /// In en, this message translates to:
  /// **'Weekly Check-in'**
  String get checkin_checkin_title;

  /// No description provided for @checkin_step_of.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String checkin_step_of(String step, String total);

  /// No description provided for @checkin_question_progress.
  ///
  /// In en, this message translates to:
  /// **'How is your progress?'**
  String get checkin_question_progress;

  /// No description provided for @checkin_progress_label.
  ///
  /// In en, this message translates to:
  /// **'Current Score/Measurement'**
  String get checkin_progress_label;

  /// No description provided for @checkin_progress_required.
  ///
  /// In en, this message translates to:
  /// **'Progress value is required'**
  String get checkin_progress_required;

  /// No description provided for @checkin_progress_invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid numeric value'**
  String get checkin_progress_invalid;

  /// No description provided for @checkin_question_adherence.
  ///
  /// In en, this message translates to:
  /// **'How was your adherence?'**
  String get checkin_question_adherence;

  /// No description provided for @checkin_adherence_label.
  ///
  /// In en, this message translates to:
  /// **'Adherence Level'**
  String get checkin_adherence_label;

  /// No description provided for @checkin_adherence_required.
  ///
  /// In en, this message translates to:
  /// **'Adherence selection is required'**
  String get checkin_adherence_required;

  /// No description provided for @checkin_adherence_completed.
  ///
  /// In en, this message translates to:
  /// **'Completed as planned'**
  String get checkin_adherence_completed;

  /// No description provided for @checkin_adherence_partial.
  ///
  /// In en, this message translates to:
  /// **'Partially completed'**
  String get checkin_adherence_partial;

  /// No description provided for @checkin_adherence_missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get checkin_adherence_missed;

  /// No description provided for @checkin_question_wellbeing.
  ///
  /// In en, this message translates to:
  /// **'How is your wellbeing?'**
  String get checkin_question_wellbeing;

  /// No description provided for @checkin_wellbeing_label.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing Level'**
  String get checkin_wellbeing_label;

  /// No description provided for @checkin_wellbeing_required.
  ///
  /// In en, this message translates to:
  /// **'Wellbeing selection is required'**
  String get checkin_wellbeing_required;

  /// No description provided for @checkin_wellbeing_good.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get checkin_wellbeing_good;

  /// No description provided for @checkin_wellbeing_okay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get checkin_wellbeing_okay;

  /// No description provided for @checkin_wellbeing_needs_support.
  ///
  /// In en, this message translates to:
  /// **'Needs support'**
  String get checkin_wellbeing_needs_support;

  /// No description provided for @checkin_question_note.
  ///
  /// In en, this message translates to:
  /// **'Add an optional note'**
  String get checkin_question_note;

  /// No description provided for @checkin_note_hint.
  ///
  /// In en, this message translates to:
  /// **'Write any thoughts or obstacles you faced.'**
  String get checkin_note_hint;

  /// No description provided for @checkin_note_label.
  ///
  /// In en, this message translates to:
  /// **'Optional Note'**
  String get checkin_note_label;

  /// No description provided for @checkin_note_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Type here...'**
  String get checkin_note_placeholder;

  /// No description provided for @checkin_support_needed_title.
  ///
  /// In en, this message translates to:
  /// **'We\'re here for you'**
  String get checkin_support_needed_title;

  /// No description provided for @checkin_support_needed_desc.
  ///
  /// In en, this message translates to:
  /// **'It sounds like you need support. Please reach out to your coach or access the help center resources for guidance.'**
  String get checkin_support_needed_desc;

  /// No description provided for @checkin_summary_title.
  ///
  /// In en, this message translates to:
  /// **'Review & Submit'**
  String get checkin_summary_title;

  /// No description provided for @checkin_submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting check-in...'**
  String get checkin_submitting;

  /// No description provided for @checkin_submit_success.
  ///
  /// In en, this message translates to:
  /// **'Check-in submitted successfully!'**
  String get checkin_submit_success;

  /// No description provided for @checkin_submit_failed.
  ///
  /// In en, this message translates to:
  /// **'Submission failed. Please try again.'**
  String get checkin_submit_failed;

  /// No description provided for @checkin_draft_invalid.
  ///
  /// In en, this message translates to:
  /// **'Please check your inputs and try again.'**
  String get checkin_draft_invalid;

  /// No description provided for @history_title.
  ///
  /// In en, this message translates to:
  /// **'Progress History'**
  String get history_title;

  /// No description provided for @history_load_error.
  ///
  /// In en, this message translates to:
  /// **'Failed to load history entries'**
  String get history_load_error;

  /// No description provided for @history_empty_state.
  ///
  /// In en, this message translates to:
  /// **'No check-in history found'**
  String get history_empty_state;

  /// No description provided for @history_avg_progress.
  ///
  /// In en, this message translates to:
  /// **'AVERAGE PROGRESS'**
  String get history_avg_progress;

  /// No description provided for @history_entries.
  ///
  /// In en, this message translates to:
  /// **'Past Entries'**
  String get history_entries;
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
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
