// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get shared_get_started => 'Get Started';

  @override
  String get shared_retry => 'Retry';

  @override
  String get shared_submit => 'Submit';

  @override
  String get shared_next => 'Next';

  @override
  String get shared_back => 'Back';

  @override
  String get shared_cancel => 'Cancel';

  @override
  String get auth_log_in => 'Log in';

  @override
  String get auth_log_in_subtitle => 'Enter your email and password';

  @override
  String get auth_email => 'Email';

  @override
  String get auth_email_required => 'Email is required';

  @override
  String get auth_email_invalid => 'Enter a valid email';

  @override
  String get auth_password => 'Password';

  @override
  String get auth_password_required => 'Password is required';

  @override
  String get auth_password_too_short =>
      'Password must be at least 6 characters';

  @override
  String get auth_remember_me => 'Remember me';

  @override
  String get auth_forgot_password => 'Forgot Password';

  @override
  String get auth_login_button => 'Login';

  @override
  String get auth_dont_have_account => 'Don\'t have an account? ';

  @override
  String get auth_sign_up => 'Sign Up';

  @override
  String get auth_create_account => 'Create Account';

  @override
  String get auth_create_account_subtitle =>
      'Create a new account to get started.';

  @override
  String get auth_name => 'Name';

  @override
  String get auth_name_required => 'Name is required';

  @override
  String get auth_confirm_password => 'Confirm Password';

  @override
  String get auth_confirm_password_required => 'Confirm password is required';

  @override
  String get auth_passwords_do_not_match => 'Passwords do not match';

  @override
  String get auth_create_account_button => 'Create Account';

  @override
  String get auth_already_have_account => 'Already have an account? ';

  @override
  String get auth_sign_in => 'Sign In';

  @override
  String get auth_or_continue_with => 'Or Continue With Account';

  @override
  String get auth_forgot_password_title => 'Forgot Password';

  @override
  String get auth_forgot_password_subtitle =>
      'Enter your email address to receive a reset link\nand regain access to your account.';

  @override
  String get auth_reset_link_sent => 'Password reset link sent to your email.';

  @override
  String get dashboard_title => 'Dashboard';

  @override
  String get dashboard_program_name => '12 Week Coaching Program';

  @override
  String get dashboard_welcome => 'Welcome';

  @override
  String get dashboard_region => 'Region';

  @override
  String get dashboard_week => 'Week';

  @override
  String get dashboard_due => 'Due';

  @override
  String get dashboard_tasks => 'Your Tasks';

  @override
  String get dashboard_weekly_checkin => 'Weekly Check-in';

  @override
  String get dashboard_checkin_pending_desc =>
      'Complete your check-in for this week.';

  @override
  String get dashboard_checkin_completed_desc =>
      'Completed check-in for this week.';

  @override
  String get dashboard_view_history => 'View Check-in History';

  @override
  String get dashboard_empty_state => 'No active program found';

  @override
  String get dashboard_error_message => 'Failed to load dashboard data';

  @override
  String get checkin_checkin_title => 'Weekly Check-in';

  @override
  String checkin_step_of(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get checkin_question_progress => 'How is your progress?';

  @override
  String get checkin_progress_label => 'Current Score/Measurement';

  @override
  String get checkin_progress_required => 'Progress value is required';

  @override
  String get checkin_progress_invalid => 'Enter a valid numeric value';

  @override
  String get checkin_question_adherence => 'How was your adherence?';

  @override
  String get checkin_adherence_label => 'Adherence Level';

  @override
  String get checkin_adherence_required => 'Adherence selection is required';

  @override
  String get checkin_adherence_completed => 'Completed as planned';

  @override
  String get checkin_adherence_partial => 'Partially completed';

  @override
  String get checkin_adherence_missed => 'Missed';

  @override
  String get checkin_question_wellbeing => 'How is your wellbeing?';

  @override
  String get checkin_wellbeing_label => 'Wellbeing Level';

  @override
  String get checkin_wellbeing_required => 'Wellbeing selection is required';

  @override
  String get checkin_wellbeing_good => 'Good';

  @override
  String get checkin_wellbeing_okay => 'Okay';

  @override
  String get checkin_wellbeing_needs_support => 'Needs support';

  @override
  String get checkin_question_note => 'Add an optional note';

  @override
  String get checkin_note_hint => 'Write any thoughts or obstacles you faced.';

  @override
  String get checkin_note_label => 'Optional Note';

  @override
  String get checkin_note_placeholder => 'Type here...';

  @override
  String get checkin_support_needed_title => 'We\'re here for you';

  @override
  String get checkin_support_needed_desc =>
      'It sounds like you need support. Please reach out to your coach or access the help center resources for guidance.';

  @override
  String get checkin_summary_title => 'Review & Submit';

  @override
  String get checkin_submitting => 'Submitting check-in...';

  @override
  String get checkin_submit_success => 'Check-in submitted successfully!';

  @override
  String get checkin_submit_failed => 'Submission failed. Please try again.';

  @override
  String get checkin_draft_invalid => 'Please check your inputs and try again.';

  @override
  String get history_title => 'Progress History';

  @override
  String get history_load_error => 'Failed to load history entries';

  @override
  String get history_empty_state => 'No check-in history found';

  @override
  String get history_avg_progress => 'AVERAGE PROGRESS';

  @override
  String get history_entries => 'Past Entries';
}
