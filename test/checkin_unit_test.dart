import 'package:flutter_test/flutter_test.dart';
import 'package:task/features/checkin/domain/entities/checkin_draft.dart';
import 'package:task/features/checkin/domain/entities/checkin_enums.dart';
import 'package:task/features/checkin/domain/entities/checkin_parser.dart';
import 'package:task/features/observability/data/redactor_builder.dart';
import 'package:task/core/services/storage_policy.dart';

void main() {
  group('Mixed Numeric Parsing & Formatting Tests', () {
    test('Parse integer 80', () {
      expect(CheckinParser.parseMixedNumeric(80), 80.0);
    });

    test('Parse double 80.4', () {
      expect(CheckinParser.parseMixedNumeric(80.4), 80.4);
    });

    test('Parse German string format "80,4"', () {
      expect(CheckinParser.parseMixedNumeric('80,4'), 80.4);
    });

    test('Parse English string format "80.4"', () {
      expect(CheckinParser.parseMixedNumeric('80.4'), 80.4);
    });

    test('Parse invalid value throws FormatException', () {
      expect(() => CheckinParser.parseMixedNumeric('invalid'),
          throwsFormatException);
    });

    test('Format numeric values for en locale', () {
      expect(CheckinParser.formatNumeric(80.4, 'en'), '80.4');
      expect(CheckinParser.formatNumeric(80, 'en'), '80');
    });

    test('Format numeric values for de locale', () {
      expect(CheckinParser.formatNumeric(80.4, 'de'), '80,4');
      expect(CheckinParser.formatNumeric(80, 'de'), '80');
    });
  });

  group('Check-In Validation Tests', () {
    test('Valid draft is valid', () {
      const draft = CheckInDraft(
        progressInput: '85.5',
        adherence: Adherence.completed,
        wellbeing: Wellbeing.good,
      );
      expect(draft.isValid, isTrue);
    });

    test('Draft with empty progress is invalid', () {
      const draft = CheckInDraft(
        progressInput: '',
        adherence: Adherence.completed,
        wellbeing: Wellbeing.good,
      );
      expect(draft.isValid, isFalse);
    });

    test('Draft with non-numeric progress is invalid', () {
      const draft = CheckInDraft(
        progressInput: 'abc',
        adherence: Adherence.completed,
        wellbeing: Wellbeing.good,
      );
      expect(draft.isValid, isFalse);
    });

    test('Draft missing adherence is invalid', () {
      const draft = CheckInDraft(
        progressInput: '80',
        wellbeing: Wellbeing.good,
      );
      expect(draft.isValid, isFalse);
    });

    test('Draft missing wellbeing is invalid', () {
      const draft = CheckInDraft(
        progressInput: '80',
        adherence: Adherence.completed,
      );
      expect(draft.isValid, isFalse);
    });
  });

  group('CheckInDraft to CheckInSubmission Mapping Tests', () {
    test('Correctly maps to submission payload', () {
      const draft = CheckInDraft(
        progressInput: '80,4',
        adherence: Adherence.partial,
        wellbeing: Wellbeing.okay,
        note: 'Some optional note',
      );
      final timestamp = DateTime(2026, 6, 10);
      final submission = draft.toSubmission(
        correlationId: 'test-corr-id',
        timestamp: timestamp,
      );

      expect(submission, isNotNull);
      expect(submission!.progressValue, 80.4);
      expect(submission.adherence, Adherence.partial);
      expect(submission.wellbeing, Wellbeing.okay);
      expect(submission.note, 'Some optional note');
      expect(submission.correlationId, 'test-corr-id');
      expect(submission.timestamp, timestamp);
    });
  });

  group('SecureStore vs PlainPreferences Storage Rules Tests', () {
    test('Identifies sensitive keys correctly', () {
      expect(StoragePolicy.classifyKey('accessToken'),
          StorageDestination.secureStore);
      expect(StoragePolicy.classifyKey('refreshToken'),
          StorageDestination.secureStore);
      expect(
          StoragePolicy.classifyKey('user_id'), StorageDestination.secureStore);
      expect(StoragePolicy.classifyKey('name'), StorageDestination.secureStore);
      expect(
          StoragePolicy.classifyKey('email'), StorageDestination.secureStore);
      expect(
          StoragePolicy.classifyKey('phone'), StorageDestination.secureStore);
      expect(StoragePolicy.classifyKey('passcode'),
          StorageDestination.secureStore);
      expect(StoragePolicy.classifyKey('note'), StorageDestination.secureStore);
    });

    test('Identifies non-sensitive keys correctly', () {
      expect(StoragePolicy.classifyKey('locale'),
          StorageDestination.plainPreferences);
      expect(StoragePolicy.classifyKey('theme'),
          StorageDestination.plainPreferences);
      expect(StoragePolicy.classifyKey('region'),
          StorageDestination.plainPreferences);
      expect(
          StoragePolicy.classifyKey('requestBody'), StorageDestination.nowhere);
    });
  });

  group('Redaction or Allowlist Builder Tests', () {
    test('Redacts sensitive keys from telemetry map', () {
      final original = {
        'region': 'Region A',
        'adherence': 'completed',
        'wellbeing_level': 'good',
        'email': 'sensitive@example.com',
        'token': 'secret_token_123',
        'progressValue': 80.4,
      };

      final redacted = RedactorBuilder.redactMap(original);

      expect(redacted['region'], 'Region A');
      expect(redacted['adherence'], 'completed');
      expect(redacted['wellbeing_level'], 'good');
      expect(redacted['email'], '[REDACTED]');
      expect(redacted['token'], '[REDACTED]');
      expect(redacted['progressValue'], '[REDACTED]');
    });

    test('Redacts strings containing emails or tokens', () {
      expect(
          RedactorBuilder.redactString('test@example.com'), '[REDACTED_EMAIL]');
      expect(RedactorBuilder.redactString('fake_access_token_123'),
          '[REDACTED_TOKEN_OR_SENSITIVE]');
    });
  });
}
