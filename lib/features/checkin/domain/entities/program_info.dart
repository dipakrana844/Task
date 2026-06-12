import 'package:equatable/equatable.dart';

class ProgramInfo extends Equatable {
  final String id;
  final String name;
  final int currentWeek;
  final DateTime nextCheckinDue;
  final String taskStatus;

  const ProgramInfo({
    required this.id,
    required this.name,
    required this.currentWeek,
    required this.nextCheckinDue,
    required this.taskStatus,
  });

  factory ProgramInfo.fromMap(Map<String, dynamic> map) {
    DateTime parsedDueDate;
    try {
      parsedDueDate = DateTime.parse(map['nextCheckinDue'] ?? '');
    } catch (_) {
      parsedDueDate = DateTime.now().add(const Duration(days: 7));
    }

    return ProgramInfo(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      currentWeek: map['currentWeek'] ?? 1,
      nextCheckinDue: parsedDueDate,
      taskStatus: map['taskStatus'] ?? 'pending',
    );
  }

  ProgramInfo copyWith({
    String? id,
    String? name,
    int? currentWeek,
    DateTime? nextCheckinDue,
    String? taskStatus,
  }) {
    return ProgramInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      currentWeek: currentWeek ?? this.currentWeek,
      nextCheckinDue: nextCheckinDue ?? this.nextCheckinDue,
      taskStatus: taskStatus ?? this.taskStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'currentWeek': currentWeek,
      'nextCheckinDue': nextCheckinDue.toIso8601String().substring(0, 10),
      'taskStatus': taskStatus,
    };
  }

  @override
  List<Object?> get props =>
      [id, name, currentWeek, nextCheckinDue, taskStatus];
}
