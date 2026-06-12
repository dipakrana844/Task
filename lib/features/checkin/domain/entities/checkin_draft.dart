import 'package:equatable/equatable.dart';
import 'checkin_enums.dart';
import 'checkin_parser.dart';
import 'checkin_submission.dart';

class CheckInDraft extends Equatable {
  final String progressInput;
  final Adherence? adherence;
  final Wellbeing? wellbeing;
  final String note;

  const CheckInDraft({
    this.progressInput = '',
    this.adherence,
    this.wellbeing,
    this.note = '',
  });

  CheckInDraft copyWith({
    String? progressInput,
    Adherence? adherence,
    Wellbeing? wellbeing,
    String? note,
  }) {
    return CheckInDraft(
      progressInput: progressInput ?? this.progressInput,
      adherence: adherence ?? this.adherence,
      wellbeing: wellbeing ?? this.wellbeing,
      note: note ?? this.note,
    );
  }

  bool get isValid {
    if (progressInput.trim().isEmpty) return false;
    try {
      final parsed = CheckinParser.parseMixedNumeric(progressInput);
      if (parsed == null) return false;
    } catch (_) {
      return false;
    }
    if (adherence == null) return false;
    if (wellbeing == null) return false;
    return true;
  }

  CheckInSubmission? toSubmission({
    required String correlationId,
    required DateTime timestamp,
  }) {
    if (!isValid) return null;
    final parsedProgress = CheckinParser.parseMixedNumeric(progressInput)!;
    return CheckInSubmission(
      correlationId: correlationId,
      progressValue: parsedProgress,
      adherence: adherence!,
      wellbeing: wellbeing!,
      note: note,
      timestamp: timestamp,
    );
  }

  @override
  List<Object?> get props => [progressInput, adherence, wellbeing, note];
}
