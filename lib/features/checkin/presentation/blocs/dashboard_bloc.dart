import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task/features/auth/domain/entities/user.dart';
import 'package:task/features/checkin/domain/entities/program_info.dart';
import 'package:task/features/checkin/domain/repositories/program_repository.dart';

enum DashboardStatus { loading, loaded, empty, error }

class DashboardState extends Equatable {
  final DashboardStatus status;
  final ProgramInfo? programInfo;
  final AppUser? user;
  final String? errorMessage;

  const DashboardState({
    required this.status,
    this.programInfo,
    this.user,
    this.errorMessage,
  });

  factory DashboardState.initial() =>
      const DashboardState(status: DashboardStatus.loading);

  DashboardState copyWith({
    DashboardStatus? status,
    ProgramInfo? programInfo,
    AppUser? user,
    String? errorMessage,
  }) {
    return DashboardState(
      status: status ?? this.status,
      programInfo: programInfo ?? this.programInfo,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, programInfo, user, errorMessage];
}

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class DashboardLoadRequested extends DashboardEvent {
  final AppUser? user;
  final bool isRefresh;
  const DashboardLoadRequested({this.user, this.isRefresh = false});

  @override
  List<Object?> get props => [user, isRefresh];
}

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final ProgramRepository _programRepository;
  int _requestVersion = 0;

  DashboardBloc({
    required ProgramRepository programRepository,
  })  : _programRepository = programRepository,
        super(DashboardState.initial()) {
    on<DashboardLoadRequested>(_onLoadRequested);
  }

  Future<void> _onLoadRequested(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    final requestVersion = ++_requestVersion;

    if (!event.isRefresh && state.status != DashboardStatus.loaded) {
      emit(state.copyWith(status: DashboardStatus.loading));
    }

    final result = await _programRepository.getActiveProgram();
    if (requestVersion != _requestVersion) {
      return;
    }

    result.fold(
      (failure) {
        if (state.status == DashboardStatus.loaded &&
            state.programInfo != null) {
          emit(state.copyWith(errorMessage: failure.message));

          emit(state.copyWith(errorMessage: null));
        } else {
          emit(state.copyWith(
            status: DashboardStatus.error,
            errorMessage: failure.message,
          ));
        }
      },
      (programInfo) {
        emit(state.copyWith(
          status: DashboardStatus.loaded,
          programInfo: programInfo,
          user: event.user ?? state.user,
          errorMessage: null,
        ));
      },
    );
  }
}
