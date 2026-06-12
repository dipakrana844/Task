import 'package:task/core/utils/utils.dart';
import '../entities/program_info.dart';
import '../entities/checkin_history_item.dart';
import '../entities/checkin_submission.dart';

abstract class ProgramRepository {
  FutureEither<ProgramInfo> getActiveProgram();
  FutureEither<List<CheckInHistoryItem>> getHistory();
  FutureEither<void> submitCheckIn(CheckInSubmission submission);
}
