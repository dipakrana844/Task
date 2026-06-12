import 'package:task/shared/shared.dart';

import 'package:task/features/auth/presentation/providers/session_bloc.dart';

class SessionListenerWrapper extends StatelessWidget {
  final Widget child;
  const SessionListenerWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionBloc, SessionState>(
      listenWhen: (prev, next) => prev.status != next.status,
      listener: (context, state) {
        if (state.status != SessionStatus.unknown) {
          if (state.status == SessionStatus.unauthenticated ||
              state.status == SessionStatus.authenticated) {
            final targetContext = rootContext;
            if (targetContext != null && targetContext.mounted) {
              targetContext.go(AppRoutes.home);
            }
          }
        }
      },
      child: child,
    );
  }
}
