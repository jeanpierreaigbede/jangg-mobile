import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/onboarding/welcome_onboarding_screen.dart';
import '../../presentation/screens/onboarding/personalize_onboarding_screen.dart';
import '../../presentation/screens/auth_choice/auth_choice_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/main_layout/main_layout.dart';
import '../../presentation/screens/auth/signup_screen.dart';
import '../../presentation/screens/auth/email_verification_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/forgot_password_screen.dart';
import '../../presentation/screens/my_courses/my_courses_screen.dart';
import '../../presentation/screens/community/community_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/notifications/notifications_screen.dart';
import '../../presentation/screens/course_detail/course_detail_screen.dart';
import '../../presentation/screens/chatbot/chatbot_screen.dart';
import '../../presentation/screens/profile/edit_profile_screen.dart';
import '../../presentation/screens/auth/change_password_screen.dart';
import '../../presentation/screens/course_intro/course_intro_screen.dart';
import '../../presentation/screens/course_overview/course_overview_screen.dart';
import '../../presentation/screens/payment/payment_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const WelcomeOnboardingScreen(),
      ),
      GoRoute(
        path: '/onboarding-personalize',
        name: 'onboarding-personalize',
        builder: (context, state) => const PersonalizeOnboardingScreen(),
      ),
      GoRoute(
        path: '/auth-choice',
        name: 'auth-choice',
        builder: (context, state) => const AuthChoiceScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/email-verification',
        name: 'email-verification',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return EmailVerificationScreen(
            email: extra?['email'],
          );
        },
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MainLayout(
          currentIndex: 0,
          child: HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/my-courses',
        name: 'my-courses',
        builder: (context, state) => const MainLayout(
          currentIndex: 1,
          child: MyCoursesScreen(),
        ),
      ),
      GoRoute(
        path: '/community',
        name: 'community',
        builder: (context, state) => const MainLayout(
          currentIndex: 2,
          child: CommunityScreen(),
        ),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const MainLayout(
          currentIndex: 3,
          child: ProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/course-intro/:courseId',
        name: 'course-intro',
        builder: (context, state) {
          final courseId = state.pathParameters['courseId']!;
          return CourseIntroScreen(courseId: courseId);
        },
      ),
      GoRoute(
        path: '/course-overview/:courseId',
        name: 'course-overview',
        builder: (context, state) {
          final courseId = state.pathParameters['courseId']!;
          return CourseOverviewScreen(courseId: courseId);
        },
      ),
      GoRoute(
        path: '/course/:courseId',
        name: 'course-detail',
        builder: (context, state) {
          final courseId = state.pathParameters['courseId']!;
          return CourseDetailScreen(courseId: courseId);
        },
      ),
      GoRoute(
        path: '/chatbot',
        name: 'chatbot',
        builder: (context, state) => const ChatbotScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        name: 'edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/change-password',
        name: 'change-password',
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: '/payment/:courseId/:videoId',
        name: 'payment',
        builder: (context, state) {
          final courseId = state.pathParameters['courseId']!;
          final videoId = state.pathParameters['videoId']!;
          final extra = state.extra as Map<String, dynamic>?;
          return PaymentScreen(
            courseId: courseId,
            videoId: videoId,
            courseTitle: extra?['courseTitle'] ?? 'Course',
            coursePrice: extra?['coursePrice']?.toDouble() ?? 95.0,
          );
        },
      ),
      // More routes will be added here
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Error: ${state.error}'),
      ),
    ),
  );
}
