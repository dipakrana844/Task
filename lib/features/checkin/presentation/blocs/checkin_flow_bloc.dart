import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task/core/services/clock.dart';
import 'package:task/features/checkin/domain/entities/checkin_draft.dart';
import 'package:task/features/checkin/domain/entities/checkin_enums.dart';
import 'package:task/features/checkin/domain/repositories/program_repository.dart';
import 'package:task/features/checkin/data/models/mock_api_client.dart';

enum CheckInFlowStatus {
  initial,
  drafting,
  submitting,
  success,
  failure,
}

class CheckInFlowState extends Equatable {
  final CheckInFlowStatus status;
  final CheckInDraft draft;
  final int currentStep;
  final String? errorMessage;
  final bool isRetryable;
  final String? validationError;

  const CheckInFlowState({
    required this.status,
    required this.draft,
    this.currentStep = 0,
    this.errorMessage,
    this.isRetryable = false,
    this.validationError,
  });

  factory CheckInFlowState.initial() => const CheckInFlowState(
        status: CheckInFlowStatus.initial,
        draft: CheckInDraft(),
      );

  CheckInFlowState copyWith({
    CheckInFlowStatus? status,
    CheckInDraft? draft,
    int? currentStep,
    String? errorMessage,
    bool? isRetryable,
    String? validationError,
  }) {
    return CheckInFlowState(
      status: status ?? this.status,
      draft: draft ?? this.draft,
      currentStep: currentStep ?? this.currentStep,
      errorMessage: errorMessage ?? this.errorMessage,
      isRetryable: isRetryable ?? this.isRetryable,
      validationError: validationError ?? this.validationError,
    );
  }

  @override
  List<Object?> get props => [
        status,
        draft,
        currentStep,
        errorMessage,
        isRetryable,
        validationError,
      ];
}

abstract class CheckInFlowEvent extends Equatable {
  const CheckInFlowEvent();
  @override
  List<Object?> get props => [];
}

class CheckInDraftChanged extends CheckInFlowEvent {
  final CheckInDraft draft;
  const CheckInDraftChanged(this.draft);
  @override
  List<Object?> get props => [draft];
}

class CheckInNextStepRequested extends CheckInFlowEvent {
  const CheckInNextStepRequested();
}

class CheckInPrevStepRequested extends CheckInFlowEvent {
  const CheckInPrevStepRequested();
}

class CheckInSubmitRequested extends CheckInFlowEvent {
  const CheckInSubmitRequested();
}

class CheckInResetRequested extends CheckInFlowEvent {
  const CheckInResetRequested();
}

class CheckInFlowBloc extends Bloc<CheckInFlowEvent, CheckInFlowState> {
  final ProgramRepository _programRepository;
  final Clock _clock;

  CheckInFlowBloc({
    required ProgramRepository programRepository,
    Clock clock = const SystemClock(),
  })  : _programRepository = programRepository,
        _clock = clock,
        super(CheckInFlowState.initial()) {
    on<CheckInDraftChanged>(_onDraftChanged);
    on<CheckInNextStepRequested>(_onNextStepRequested);
    on<CheckInPrevStepRequested>(_onPrevStepRequested);
    on<CheckInSubmitRequested>(_onSubmitRequested);
    on<CheckInResetRequested>(_onResetRequested);
  }

  void _onDraftChanged(
    CheckInDraftChanged event,
    Emitter<CheckInFlowState> emit,
  ) {
    emit(state.copyWith(
      draft: event.draft,
      status: CheckInFlowStatus.drafting,
      validationError: null,
    ));
  }

  void _onNextStepRequested(
    CheckInNextStepRequested event,
    Emitter<CheckInFlowState> emit,
  ) {
    final step = state.currentStep;

    if (step == 0) {
      if (state.draft.progressInput.trim().isEmpty) {
        emit(state.copyWith(validationError: 'checkin.progress_required'));
        return;
      }
      try {
        final parsed = double.tryParse(
            state.draft.progressInput.trim().replaceAll(',', '.'));
        if (parsed == null) {
          emit(state.copyWith(validationError: 'checkin.progress_invalid'));
          return;
        }
      } catch (_) {
        emit(state.copyWith(validationError: 'checkin.progress_invalid'));
        return;
      }
    } else if (step == 1) {
      if (state.draft.adherence == null) {
        emit(state.copyWith(validationError: 'checkin.adherence_required'));
        return;
      }
    } else if (step == 2) {
      if (state.draft.wellbeing == null) {
        emit(state.copyWith(validationError: 'checkin.wellbeing_required'));
        return;
      }

      if (state.draft.wellbeing == Wellbeing.needsSupport) {
        emit(state.copyWith(currentStep: 4, validationError: null));
        return;
      } else {
        emit(state.copyWith(currentStep: 3, validationError: null));
        return;
      }
    } else if (step == 3) {
      emit(state.copyWith(currentStep: 5, validationError: null));
      return;
    } else if (step == 4) {
      emit(state.copyWith(currentStep: 3, validationError: null));
      return;
    }

    if (step < 5) {
      emit(state.copyWith(currentStep: step + 1, validationError: null));
    }
  }

  void _onPrevStepRequested(
    CheckInPrevStepRequested event,
    Emitter<CheckInFlowState> emit,
  ) {
    final step = state.currentStep;

    if (step == 5) {
      emit(state.copyWith(currentStep: 3, validationError: null));
    } else if (step == 3) {
      if (state.draft.wellbeing == Wellbeing.needsSupport) {
        emit(state.copyWith(currentStep: 4, validationError: null));
      } else {
        emit(state.copyWith(currentStep: 2, validationError: null));
      }
    } else if (step == 4) {
      emit(state.copyWith(currentStep: 2, validationError: null));
    } else if (step > 0) {
      emit(state.copyWith(currentStep: step - 1, validationError: null));
    }
  }

  Future<void> _onSubmitRequested(
    CheckInSubmitRequested event,
    Emitter<CheckInFlowState> emit,
  ) async {
    if (state.status == CheckInFlowStatus.submitting ||
        state.status == CheckInFlowStatus.success) {
      return;
    }

    if (!state.draft.isValid) {
      emit(state.copyWith(
        validationError: 'checkin.draft_invalid',
        errorMessage: 'Invalid inputs',
      ));
      return;
    }

    emit(state.copyWith(
        status: CheckInFlowStatus.submitting,
        validationError: null,
        errorMessage: null));

    final correlationId = 'correlation-${_clock.now().millisecondsSinceEpoch}';
    final submission = state.draft.toSubmission(
      correlationId: correlationId,
      timestamp: _clock.now(),
    );

    if (submission == null) {
      emit(state.copyWith(
          status: CheckInFlowStatus.failure,
          errorMessage: 'Submission creation failed'));
      return;
    }

    final result = await _programRepository.submitCheckIn(submission);

    result.fold(
      (failure) {
        final isRetryable = failure is ApiFailure ? failure.isRetryable : false;
        emit(state.copyWith(
          status: CheckInFlowStatus.failure,
          errorMessage: failure.message,
          isRetryable: isRetryable,
        ));
      },
      (_) {
        emit(state.copyWith(
          status: CheckInFlowStatus.success,
          currentStep: 0,
        ));
      },
    );
  }

  void _onResetRequested(
    CheckInResetRequested event,
    Emitter<CheckInFlowState> emit,
  ) {
    emit(CheckInFlowState.initial());
  }
}
