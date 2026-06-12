// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get shared_get_started => 'Loslegen';

  @override
  String get shared_retry => 'Wiederholen';

  @override
  String get shared_submit => 'Absenden';

  @override
  String get shared_next => 'Weiter';

  @override
  String get shared_back => 'Zurück';

  @override
  String get shared_cancel => 'Abbrechen';

  @override
  String get auth_log_in => 'Einloggen';

  @override
  String get auth_log_in_subtitle =>
      'Geben Sie Ihre E-Mail-Adresse und Ihr Passwort ein';

  @override
  String get auth_email => 'E-Mail-Adresse';

  @override
  String get auth_email_required => 'E-Mail ist erforderlich';

  @override
  String get auth_email_invalid => 'Geben Sie eine gültige E-Mail-Adresse ein';

  @override
  String get auth_password => 'Passwort';

  @override
  String get auth_password_required => 'Passwort ist erforderlich';

  @override
  String get auth_password_too_short =>
      'Das Passwort muss mindestens 6 Zeichen lang sein';

  @override
  String get auth_remember_me => 'Angemeldet bleiben';

  @override
  String get auth_forgot_password => 'Passwort vergessen';

  @override
  String get auth_login_button => 'Einloggen';

  @override
  String get auth_dont_have_account => 'Haben Sie noch kein Konto? ';

  @override
  String get auth_sign_up => 'Registrieren';

  @override
  String get auth_create_account => 'Konto erstellen';

  @override
  String get auth_create_account_subtitle =>
      'Erstellen Sie ein neues Konto, um loszulegen.';

  @override
  String get auth_name => 'Name';

  @override
  String get auth_name_required => 'Name ist erforderlich';

  @override
  String get auth_confirm_password => 'Passwort bestätigen';

  @override
  String get auth_confirm_password_required =>
      'Passwortbestätigung ist erforderlich';

  @override
  String get auth_passwords_do_not_match => 'Passwörter stimmen nicht überein';

  @override
  String get auth_create_account_button => 'Konto erstellen';

  @override
  String get auth_already_have_account => 'Haben Sie bereits ein Konto? ';

  @override
  String get auth_sign_in => 'Einloggen';

  @override
  String get auth_or_continue_with => 'Oder fahren Sie mit Ihrem Konto fort';

  @override
  String get auth_forgot_password_title => 'Passwort vergessen';

  @override
  String get auth_forgot_password_subtitle =>
      'Geben Sie Ihre E-Mail-Adresse ein, um einen Link zum Zurücksetzen\nzu erhalten und wieder Zugriff auf Ihr Konto zu erlangen.';

  @override
  String get auth_reset_link_sent =>
      'Link zum Zurücksetzen des Passworts wurde an Ihre E-Mail-Adresse gesendet.';

  @override
  String get dashboard_title => 'Dashboard';

  @override
  String get dashboard_program_name => '12-Wochen-Coaching-Programm';

  @override
  String get dashboard_welcome => 'Willkommen';

  @override
  String get dashboard_region => 'Region';

  @override
  String get dashboard_week => 'Woche';

  @override
  String get dashboard_due => 'Fällig';

  @override
  String get dashboard_tasks => 'Ihre Aufgaben';

  @override
  String get dashboard_weekly_checkin => 'Wöchentlicher Check-in';

  @override
  String get dashboard_checkin_pending_desc =>
      'Schließen Sie Ihren Check-in für diese Woche ab.';

  @override
  String get dashboard_checkin_completed_desc =>
      'Check-in für diese Woche abgeschlossen.';

  @override
  String get dashboard_view_history => 'Check-in-Verlauf anzeigen';

  @override
  String get dashboard_empty_state => 'Kein aktives Programm gefunden';

  @override
  String get dashboard_error_message => 'Fehler beim Laden der Dashboard-Daten';

  @override
  String get checkin_checkin_title => 'Wöchentlicher Check-in';

  @override
  String checkin_step_of(String step, String total) {
    return 'Schritt $step von $total';
  }

  @override
  String get checkin_question_progress => 'Wie ist Ihr Fortschritt?';

  @override
  String get checkin_progress_label => 'Aktueller Wert/Messung';

  @override
  String get checkin_progress_required => 'Fortschrittswert ist erforderlich';

  @override
  String get checkin_progress_invalid =>
      'Geben Sie einen gültigen numerischen Wert ein';

  @override
  String get checkin_question_adherence => 'Wie war Ihre Einhaltung?';

  @override
  String get checkin_adherence_label => 'Einhaltungsgrad';

  @override
  String get checkin_adherence_required =>
      'Auswahl der Einhaltung ist erforderlich';

  @override
  String get checkin_adherence_completed => 'Wie geplant abgeschlossen';

  @override
  String get checkin_adherence_partial => 'Teilweise abgeschlossen';

  @override
  String get checkin_adherence_missed => 'Verpasst';

  @override
  String get checkin_question_wellbeing => 'Wie ist Ihr Wohlbefinden?';

  @override
  String get checkin_wellbeing_label => 'Wohlbefinden';

  @override
  String get checkin_wellbeing_required =>
      'Auswahl des Wohlbefindens ist erforderlich';

  @override
  String get checkin_wellbeing_good => 'Gut';

  @override
  String get checkin_wellbeing_okay => 'Okay';

  @override
  String get checkin_wellbeing_needs_support => 'Benötigt Unterstützung';

  @override
  String get checkin_question_note => 'Fügen Sie eine optionale Notiz hinzu';

  @override
  String get checkin_note_hint =>
      'Schreiben Sie Gedanken oder Hindernisse auf, auf die Sie gestoßen sind.';

  @override
  String get checkin_note_label => 'Optionale Notiz';

  @override
  String get checkin_note_placeholder => 'Tippen Sie hier...';

  @override
  String get checkin_support_needed_title => 'Wir sind für Sie da';

  @override
  String get checkin_support_needed_desc =>
      'Es sieht so aus, als ob Sie Unterstützung benötigen. Bitte wenden Sie sich an Ihren Coach oder nutzen Sie die Ressourcen des Hilfezentrums.';

  @override
  String get checkin_summary_title => 'Überprüfen & Absenden';

  @override
  String get checkin_submitting => 'Check-in wird übermittelt...';

  @override
  String get checkin_submit_success => 'Check-in erfolgreich übermittelt!';

  @override
  String get checkin_submit_failed =>
      'Übermittlung fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get checkin_draft_invalid =>
      'Bitte überprüfen Sie Ihre Eingaben und versuchen Sie es erneut.';

  @override
  String get history_title => 'Fortschrittsverlauf';

  @override
  String get history_load_error => 'Fehler beim Laden der Verlaufseinträge';

  @override
  String get history_empty_state => 'Kein Check-in-Verlauf gefunden';

  @override
  String get history_avg_progress => 'DURCHSCHNITTLICHER FORTSCHRITT';

  @override
  String get history_entries => 'Vergangene Einträge';
}
