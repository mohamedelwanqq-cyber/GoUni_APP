/// Test fixtures for unit tests
library;

/// Sample user data for testing
const Map<String, dynamic> testUser = {
  'uid': 'test_user_123',
  'email': 'test@example.com',
  'name': 'Test User',
  'role': 'student',
  'createdAt': '2024-01-01T00:00:00.000Z',
};

/// Sample university data for testing
const Map<String, dynamic> testUniversity = {
  'id': 'uni_001',
  'nameAr': 'جامعة القاهرة',
  'nameEn': 'Cairo University',
  'location': 'Cairo, Egypt',
  'type': 'public',
  'tuitionFees': 5000,
};

/// Sample application data for testing
const Map<String, dynamic> testApplication = {
  'id': 'app_001',
  'studentId': 'test_user_123',
  'universityId': 'uni_001',
  'major': 'Computer Science',
  'status': 'pending',
  'createdAt': '2024-01-01T00:00:00.000Z',
};

/// Sample verification code data for testing
const Map<String, dynamic> testVerificationCode = {
  'email': 'test@example.com',
  'code': '123456',
  'createdAt': '2024-01-01T00:00:00.000Z',
  'expiresAt': '2024-01-01T00:10:00.000Z',
  'attempts': 0,
  'used': false,
};

/// Valid email addresses for testing
const List<String> validEmails = [
  'test@example.com',
  'user.name@domain.co.uk',
  'user+tag@example.org',
];

/// Invalid email addresses for testing
const List<String> invalidEmails = [
  'invalid-email',
  '@test.com',
  'test@',
  'test@.com',
  'test@domain',
];

/// Sample OTP codes for testing
const List<String> validOtpCodes = [
  '123456',
  '000000',
  '999999',
];

/// Invalid OTP codes for testing
const List<String> invalidOtpCodes = [
  '12345',
  '1234567',
  'abcdef',
  '123 456',
];
