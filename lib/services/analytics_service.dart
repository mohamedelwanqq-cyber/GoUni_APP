import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Service for tracking user actions and app events using Firebase Analytics.
/// 
/// This service provides a singleton instance for logging events throughout the app.
/// All events are logged asynchronously and errors are handled gracefully to avoid
/// blocking the main thread.
/// 
/// Example:
/// ```dart
/// await AnalyticsService.instance.logOtpRequestSent(
///   email: 'user@example.com',
///   platform: 'Web',
/// );
/// ```
class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();

  FirebaseAnalytics? _analytics;
  bool _initialized = false;

  /// Initialize Firebase Analytics
  /// 
  /// Should be called once during app initialization, typically in main.dart
  /// after Firebase initialization.
  Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      _analytics = FirebaseAnalytics.instance;
      await _analytics?.setAnalyticsCollectionEnabled(true);
      _initialized = true;
      
      if (kDebugMode) {
        debugPrint('✅ AnalyticsService initialized');
      }
    } catch (e) {
      debugPrint('❌ Failed to initialize AnalyticsService: $e');
      // Don't throw - analytics should not block app functionality
    }
  }

  /// Log OTP request sent event
  /// 
  /// @param email - User's email address
  /// @param platform - Platform (Web/Android/iOS)
  Future<void> logOtpRequestSent({
    required String email,
    required String platform,
  }) async {
    try {
      await _analytics?.logEvent(
        name: 'otp_request_sent',
        parameters: {
          'email': email,
          'timestamp': DateTime.now().toIso8601String(),
          'platform': platform,
        },
      );
    } catch (e) {
      debugPrint('❌ Failed to log otp_request_sent: $e');
    }
  }

  /// Log OTP verification success event
  /// 
  /// @param email - User's email address
  /// @param verificationTimeMs - Time taken to verify in milliseconds
  /// @param attempts - Number of verification attempts
  Future<void> logOtpVerificationSuccess({
    required String email,
    required int verificationTimeMs,
    required int attempts,
  }) async {
    try {
      await _analytics?.logEvent(
        name: 'otp_verification_success',
        parameters: {
          'email': email,
          'verification_time_ms': verificationTimeMs,
          'attempts': attempts,
        },
      );
    } catch (e) {
      debugPrint('❌ Failed to log otp_verification_success: $e');
    }
  }

  /// Log OTP verification failed event
  /// 
  /// @param email - User's email address
  /// @param failureReason - Reason for failure (invalid_code, expired, too_many_attempts)
  /// @param attemptNumber - Current attempt number
  Future<void> logOtpVerificationFailed({
    required String email,
    required String failureReason,
    required int attemptNumber,
  }) async {
    try {
      await _analytics?.logEvent(
        name: 'otp_verification_failed',
        parameters: {
          'email': email,
          'failure_reason': failureReason,
          'attempt_number': attemptNumber,
        },
      );
    } catch (e) {
      debugPrint('❌ Failed to log otp_verification_failed: $e');
    }
  }

  /// Log user registration complete event
  /// 
  /// @param email - User's email address
  /// @param role - User role (student/admin)
  /// @param registrationTimeMs - Time taken to register in milliseconds
  Future<void> logUserRegistrationComplete({
    required String email,
    required String role,
    required int registrationTimeMs,
  }) async {
    try {
      await _analytics?.logEvent(
        name: 'user_registration_complete',
        parameters: {
          'email': email,
          'role': role,
          'registration_time_ms': registrationTimeMs,
        },
      );
    } catch (e) {
      debugPrint('❌ Failed to log user_registration_complete: $e');
    }
  }

  /// Log application submitted event
  /// 
  /// @param universityId - University ID
  /// @param studentId - Student ID
  /// @param program - Program name
  Future<void> logApplicationSubmitted({
    required String universityId,
    required String studentId,
    required String program,
  }) async {
    try {
      await _analytics?.logEvent(
        name: 'application_submitted',
        parameters: {
          'university_id': universityId,
          'student_id': studentId,
          'program': program,
        },
      );
    } catch (e) {
      debugPrint('❌ Failed to log application_submitted: $e');
    }
  }

  /// Set custom user property: is_verified
  /// 
  /// @param isVerified - Whether user is verified
  Future<void> setUserVerified(bool isVerified) async {
    try {
      await _analytics?.setUserProperty(name: 'is_verified', value: isVerified.toString());
    } catch (e) {
      debugPrint('❌ Failed to set user_verified: $e');
    }
  }

  /// Set custom user property: user_role
  /// 
  /// @param role - User role (student/admin)
  Future<void> setUserRole(String role) async {
    try {
      await _analytics?.setUserProperty(name: 'user_role', value: role);
    } catch (e) {
      debugPrint('❌ Failed to set user_role: $e');
    }
  }

  /// Set custom user property: registration_date
  /// 
  /// @param date - Registration date
  Future<void> setRegistrationDate(DateTime date) async {
    try {
      await _analytics?.setUserProperty(
        name: 'registration_date',
        value: date.toIso8601String(),
      );
    } catch (e) {
      debugPrint('❌ Failed to set registration_date: $e');
    }
  }

  /// Set custom user property: total_applications
  /// 
  /// @param count - Total number of applications
  Future<void> setTotalApplications(int count) async {
    try {
      await _analytics?.setUserProperty(name: 'total_applications', value: count.toString());
    } catch (e) {
      debugPrint('❌ Failed to set total_applications: $e');
    }
  }

  /// Set user ID for analytics
  /// 
  /// @param userId - User ID
  Future<void> setUserId(String userId) async {
    try {
      await _analytics?.setUserId(id: userId);
    } catch (e) {
      debugPrint('❌ Failed to set user ID: $e');
    }
  }

  /// Log screen view event
  /// 
  /// @param screenName - Name of the screen
  /// @param screenClass - Optional screen class
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    try {
      await _analytics?.logScreenView(
        screenName: screenName,
        screenClassOverride: screenClass,
      );
    } catch (e) {
      debugPrint('❌ Failed to log screen view: $e');
    }
  }

  /// Reset analytics data (for testing or logout)
  Future<void> reset() async {
    try {
      await _analytics?.resetAnalyticsData();
    } catch (e) {
      debugPrint('❌ Failed to reset analytics: $e');
    }
  }
}
