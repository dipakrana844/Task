import 'package:go_router/go_router.dart';
import 'package:task/core/routing/global_navigator.dart';
import 'package:task/core/routing/app_routes.dart';

import 'package:task/features/checkin/presentation/screens/dashboard_screen.dart';
import 'package:task/features/checkin/presentation/screens/checkin_flow_screen.dart';
import 'package:task/features/checkin/presentation/screens/history_screen.dart';

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.home,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.home,
      name: 'dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.checkIn,
      name: 'check-in',
      builder: (context, state) => const CheckInFlowScreen(),
    ),
    GoRoute(
      path: AppRoutes.history,
      name: 'history',
      builder: (context, state) => const HistoryScreen(),
    ),
  ],
);
