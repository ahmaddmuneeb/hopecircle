import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../presentation/auth/splash_screen.dart';
import '../../presentation/auth/login_screen.dart';
import '../../presentation/auth/register_screen.dart';
import '../../presentation/auth/role_selection_screen.dart';
import '../../presentation/admin/admin_dashboard.dart';
import '../../presentation/admin/case_management_screen.dart';
import '../../presentation/admin/user_management_screen.dart';
import '../../presentation/donor/donor_home_screen.dart';
import '../../presentation/donor/browse_cases_screen.dart';
import '../../presentation/donor/case_detail_screen.dart';
import '../../presentation/donor/donate_screen.dart';
import '../../presentation/donor/donation_history_screen.dart';
import '../../presentation/recipient/recipient_home_screen.dart';
import '../../presentation/recipient/submit_case_screen.dart';
import '../../presentation/recipient/case_status_screen.dart';
import '../../presentation/recipient/confirm_receipt_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation.startsWith('/auth') ||
          state.matchedLocation == '/splash';

      if (!isLoggedIn && !isAuthRoute) return '/auth/login';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/auth/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/auth/role-selection',
        builder: (_, state) {
          final uid = state.extra as String;
          return RoleSelectionScreen(uid: uid);
        },
      ),

      // Admin Routes
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminDashboard(),
        routes: [
          GoRoute(
            path: 'cases',
            builder: (_, __) => const CaseManagementScreen(),
          ),
          GoRoute(
            path: 'users',
            builder: (_, __) => const UserManagementScreen(),
          ),
        ],
      ),

      // Donor Routes
      GoRoute(
        path: '/donor',
        builder: (_, __) => const DonorHomeScreen(),
        routes: [
          GoRoute(
            path: 'browse',
            builder: (_, __) => const BrowseCasesScreen(),
          ),
          GoRoute(
            path: 'case/:id',
            builder: (_, state) => CaseDetailScreen(caseId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'donate/:caseId',
            builder: (_, state) => DonateScreen(caseId: state.pathParameters['caseId']!),
          ),
          GoRoute(
            path: 'history',
            builder: (_, __) => const DonationHistoryScreen(),
          ),
        ],
      ),

      // Recipient Routes
      GoRoute(
        path: '/recipient',
        builder: (_, __) => const RecipientHomeScreen(),
        routes: [
          GoRoute(
            path: 'submit',
            builder: (_, __) => const SubmitCaseScreen(),
          ),
          GoRoute(
            path: 'case-status',
            builder: (_, __) => const CaseStatusScreen(),
          ),
          GoRoute(
            path: 'confirm-receipt/:donationId',
            builder: (_, state) => ConfirmReceiptScreen(
              donationId: state.pathParameters['donationId']!,
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});
