import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:task/core/imports/packages_imports.dart';
import 'package:task/core/utils/utils.dart';
import 'package:task/features/checkin/domain/entities/checkin_enums.dart';
import 'package:task/features/checkin/domain/entities/checkin_draft.dart';
import 'package:task/features/checkin/domain/entities/checkin_submission.dart';
import 'package:task/features/checkin/domain/entities/checkin_history_item.dart';
import 'package:task/features/checkin/domain/entities/program_info.dart';
import 'package:task/features/checkin/domain/repositories/program_repository.dart';
import 'package:task/features/checkin/presentation/blocs/checkin_flow_bloc.dart';
import 'package:task/features/checkin/presentation/blocs/dashboard_bloc.dart';
import 'package:task/features/checkin/data/models/mock_api_client.dart';
import 'package:task/core/services/clock.dart';

class FakeClock implements Clock {
  DateTime time = DateTime(2026, 6, 10);
  @override
  DateTime now() => time;
}

class FakeProgramRepository implements ProgramRepository {
  bool submitCalled = false;
  int submitCount = 0;
  Either<Failure, void> submitResult = right<Failure, void>(null);
  Either<Failure, ProgramInfo> programResult =
      left<Failure, ProgramInfo>(const ServerFailure('Init'));

  FakeProgramRepository() {
    programResult = right<Failure, ProgramInfo>(ProgramInfo(
      id: 'p1',
      name: 'Test Program',
      currentWeek: 1,
      nextCheckinDue: DateTime(2026, 6, 17),
      taskStatus: 'pending',
    ));
  }

  @override
  FutureEither<ProgramInfo> getActiveProgram() async => programResult;

  @override
  FutureEither<List<CheckInHistoryItem>> getHistory() async =>
      right<Failure, List<CheckInHistoryItem>>([]);

  @override
  FutureEither<void> submitCheckIn(CheckInSubmission submission) async {
    submitCalled = true;
    submitCount++;
    return submitResult;
  }
}

class DelayedProgramRepository implements ProgramRepository {
  final List<Completer<Either<Failure, ProgramInfo>>> programLoads = [];

  @override
  FutureEither<ProgramInfo> getActiveProgram() {
    if (programLoads.isEmpty) {
      return Future.value(
          left<Failure, ProgramInfo>(const ServerFailure('No queued load')));
    }
    return programLoads.removeAt(0).future;
  }

  @override
  FutureEither<List<CheckInHistoryItem>> getHistory() async {
    return right<Failure, List<CheckInHistoryItem>>([]);
  }

  @override
  FutureEither<void> submitCheckIn(CheckInSubmission submission) async {
    return right<Failure, void>(null);
  }
}

void main() {
  late FakeProgramRepository fakeRepo;
  late FakeClock fakeClock;

  setUp(() {
    fakeRepo = FakeProgramRepository();
    fakeClock = FakeClock();
  });

  group('CheckInFlowBloc Tests', () {
    test('Successful submission flow state transitions', () async {
      final bloc =
          CheckInFlowBloc(programRepository: fakeRepo, clock: fakeClock);

      // Fill draft
      bloc.add(const CheckInDraftChanged(CheckInDraft(
        progressInput: '80',
        adherence: Adherence.completed,
        wellbeing: Wellbeing.good,
      )));

      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CheckInFlowState>((s) => s.draft.isValid)),
      );

      // Submit
      bloc.add(const CheckInSubmitRequested());

      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CheckInFlowState>(
            (s) => s.status == CheckInFlowStatus.success)),
      );

      expect(fakeRepo.submitCalled, isTrue);
      expect(fakeRepo.submitCount, 1);
    });

    test('Validation failure on invalid inputs', () async {
      final bloc =
          CheckInFlowBloc(programRepository: fakeRepo, clock: fakeClock);

      // Invalid input (empty)
      bloc.add(const CheckInDraftChanged(CheckInDraft(
        progressInput: '',
        adherence: Adherence.completed,
        wellbeing: Wellbeing.good,
      )));

      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CheckInFlowState>(
            (s) => s.status == CheckInFlowStatus.drafting)),
      );

      bloc.add(const CheckInSubmitRequested());

      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CheckInFlowState>(
            (s) => s.validationError == 'checkin.draft_invalid')),
      );

      expect(bloc.state.status, CheckInFlowStatus.drafting);
      expect(fakeRepo.submitCalled, isFalse);
    });

    test('Repository timeout/offline failure preserves draft and is retryable',
        () async {
      fakeRepo.submitResult = left<Failure, void>(const ApiFailure(
        'Offline',
        errorCode: 'offline',
        isRetryable: true,
      ));

      final bloc =
          CheckInFlowBloc(programRepository: fakeRepo, clock: fakeClock);

      const draft = CheckInDraft(
        progressInput: '80',
        adherence: Adherence.completed,
        wellbeing: Wellbeing.good,
      );

      bloc.add(const CheckInDraftChanged(draft));
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CheckInFlowState>(
            (s) => s.status == CheckInFlowStatus.drafting)),
      );

      bloc.add(const CheckInSubmitRequested());

      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CheckInFlowState>(
            (s) => s.status == CheckInFlowStatus.failure)),
      );

      expect(bloc.state.isRetryable, isTrue);
      expect(bloc.state.draft, draft); // Preserved draft
    });

    test('Double-tap submit prevents duplicate submissions', () async {
      final bloc =
          CheckInFlowBloc(programRepository: fakeRepo, clock: fakeClock);

      bloc.add(const CheckInDraftChanged(CheckInDraft(
        progressInput: '80',
        adherence: Adherence.completed,
        wellbeing: Wellbeing.good,
      )));

      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CheckInFlowState>(
            (s) => s.status == CheckInFlowStatus.drafting)),
      );

      // Trigger twice rapidly
      bloc.add(const CheckInSubmitRequested());
      bloc.add(const CheckInSubmitRequested());

      await expectLater(
        bloc.stream,
        emitsThrough(predicate<CheckInFlowState>(
            (s) => s.status == CheckInFlowStatus.success)),
      );

      expect(fakeRepo.submitCount, 1);
    });
  });

  group('DashboardBloc & 401 unauthorized Tests', () {
    test('Dashboard refresh failure does not overwrite loaded state', () async {
      final bloc = DashboardBloc(programRepository: fakeRepo);

      // 1. Success load
      bloc.add(const DashboardLoadRequested());
      await expectLater(
        bloc.stream,
        emitsThrough(predicate<DashboardState>(
            (s) => s.status == DashboardStatus.loaded)),
      );
      expect(bloc.state.programInfo, isNotNull);

      // 2. Refresh failure
      fakeRepo.programResult = left<Failure, ProgramInfo>(const ApiFailure(
          '401 Unauthorized',
          errorCode: 'unauthorized',
          statusCode: 401));
      bloc.add(const DashboardLoadRequested(isRefresh: true));

      await expectLater(
        bloc.stream,
        emitsThrough(predicate<DashboardState>(
            (s) => s.errorMessage == '401 Unauthorized')),
      );

      // Stays loaded, preserves programInfo
      expect(bloc.state.status, DashboardStatus.loaded);
      expect(bloc.state.programInfo, isNotNull);
    });

    test('Delayed stale dashboard load cannot overwrite newer successful state',
        () async {
      final repo = DelayedProgramRepository();
      final firstLoad = Completer<Either<Failure, ProgramInfo>>();
      final secondLoad = Completer<Either<Failure, ProgramInfo>>();
      repo.programLoads.addAll([firstLoad, secondLoad]);

      final bloc = DashboardBloc(programRepository: repo);
      bloc.add(const DashboardLoadRequested());
      await Future<void>.delayed(Duration.zero);

      bloc.add(const DashboardLoadRequested(isRefresh: true));
      await Future<void>.delayed(Duration.zero);

      secondLoad.complete(right<Failure, ProgramInfo>(ProgramInfo(
        id: 'new',
        name: 'New Program',
        currentWeek: 9,
        nextCheckinDue: DateTime(2026, 6, 15),
        taskStatus: 'pending',
      )));

      await expectLater(
        bloc.stream,
        emitsThrough(
            predicate<DashboardState>((s) => s.programInfo?.id == 'new')),
      );

      firstLoad.complete(right<Failure, ProgramInfo>(ProgramInfo(
        id: 'old',
        name: 'Old Program',
        currentWeek: 8,
        nextCheckinDue: DateTime(2026, 6, 8),
        taskStatus: 'pending',
      )));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.programInfo?.id, 'new');
      await bloc.close();
    });
  });
}
