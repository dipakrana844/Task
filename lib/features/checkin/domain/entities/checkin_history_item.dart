import 'package:equatable/equatable.dart';
import 'checkin_enums.dart';
import 'checkin_parser.dart';

class CheckInHistoryItem extends Equatable {
  final String id;
  final DateTime date;
  final double? progressValue;
  final Adherence adherence;
  final Wellbeing wellbeing;
  final String? note;

  const CheckInHistoryItem({
    required this.id,
    required this.date,
    this.progressValue,
    required this.adherence,
    required this.wellbeing,
    this.note,
  });

  factory CheckInHistoryItem.fromMap(Map<String, dynamic> map) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(map['date'] ?? map['timestamp'] ?? '');
    } catch (_) {
      parsedDate = DateTime.now();
    }

    double? progress;
    if (map.containsKey('progressValue')) {
      try {
        progress = CheckinParser.parseMixedNumeric(map['progressValue']);
      } catch (_) {
        progress = null;
      }
    }

    return CheckInHistoryItem(
      id: map['id'] ?? map['correlationId'] ?? '',
      date: parsedDate,
      progressValue: progress,
      adherence: Adherence.fromMapValue(map['adherence'] ?? ''),
      wellbeing: Wellbeing.fromMapValue(map['wellbeing'] ?? ''),
      note: map['note'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String().substring(0, 10),
      'progressValue': progressValue,
      'adherence': adherence.toMapValue(),
      'wellbeing': wellbeing.toMapValue(),
      'note': note,
    };
  }

  @override
  List<Object?> get props =>
      [id, date, progressValue, adherence, wellbeing, note];
}
