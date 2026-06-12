import 'package:equatable/equatable.dart';
import 'checkin_enums.dart';

class CheckInSubmission extends Equatable {
  final String correlationId;
  final double progressValue;
  final Adherence adherence;
  final Wellbeing wellbeing;
  final String note;
  final DateTime timestamp;

  const CheckInSubmission({
    required this.correlationId,
    required this.progressValue,
    required this.adherence,
    required this.wellbeing,
    required this.note,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'correlationId': correlationId,
      'progressValue': progressValue,
      'adherence': adherence.toMapValue(),
      'wellbeing': wellbeing.toMapValue(),
      'note': note,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        correlationId,
        progressValue,
        adherence,
        wellbeing,
        note,
        timestamp,
      ];
}
