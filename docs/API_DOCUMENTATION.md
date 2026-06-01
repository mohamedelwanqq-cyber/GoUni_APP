# GoUni API Documentation

## Overview

This document describes all API endpoints, request/response formats, error codes, and authentication methods for the GoUni application.

## Authentication

All API endpoints require authentication using Firebase Auth tokens.

### Headers

```
Authorization: Bearer <firebase_token>
Content-Type: application/json
```

## Firestore Collections

### users
Collection for storing user information.

**Fields:**
- `uid` (string): User ID
- `email` (string): User email
- `name` (string): User name
- `role` (string): User role ('student' | 'admin')
- `adminRole` (string): Admin role ('super' | 'agent' | 'staff')
- `createdAt` (timestamp): Creation date
- `updatedAt` (timestamp): Last update date

### universities
Collection for storing university information.

**Fields:**
- `id` (string): University ID
- `nameAr` (string): University name in Arabic
- `nameEn` (string): University name in English
- `location` (string): University location
- `type` (string): University type ('private' | 'public' | 'international')
- `tuitionFees` (number): Annual tuition fees
- `majors` (array): List of available majors
- `searchIndex` (array): Search keywords for indexing

### applications
Collection for storing student applications.

**Fields:**
- `id` (string): Application ID
- `studentId` (string): Student ID
- `universityId` (string): University ID
- `major` (string): Applied major
- `status` (string): Application status ('pending' | 'approved' | 'rejected')
- `createdAt` (timestamp): Creation date
- `updatedAt` (timestamp): Last update date

### payments
Collection for storing payment information.

**Fields:**
- `id` (string): Payment ID
- `studentId` (string): Student ID
- `applicationId` (string): Application ID
- `amount` (number): Payment amount
- `status` (string): Payment status ('required' | 'pending_verification' | 'paid' | 'rejected')
- `paymentMethod` (string): Payment method ('vodafone_cash' | 'instapay' | 'fawry' | 'visa')
- `paymentReference` (string): Payment reference number
- `receiptUrl` (string): Receipt image URL
- `createdAt` (timestamp): Creation date
- `submittedAt` (timestamp): Submission date
- `verifiedAt` (timestamp): Verification date

### verification_codes
Collection for storing OTP verification codes.

**Fields:**
- `email` (string): User email
- `code` (string): OTP code (6 digits)
- `createdAt` (timestamp): Creation date
- `expiresAt` (timestamp): Expiration date
- `attempts` (number): Number of attempts
- `used` (boolean): Whether code has been used

### application_requests
Collection for storing application requests.

**Fields:**
- `id` (string): Request ID
- `studentId` (string): Student ID
- `studentName` (string): Student name
- `universityId` (string): University ID
- `major` (string): Applied major
- `requestType` (string): Request type ('university' | 'package' | 'lead')
- `status` (string): Request status ('new' | 'seen' | 'assigned')
- `assignedTo` (string): Admin ID assigned to request
- `assignedToName` (string): Admin name
- `createdAt` (timestamp): Creation date
- `seenAt` (timestamp): Date when request was seen

### rate_limits
Collection for rate limiting.

**Fields:**
- `email` (string): User email
- `requests` (array): Array of request timestamps
- `createdAt` (timestamp): Creation date
- `updatedAt` (timestamp): Last update date

## Cloud Functions

### sendVerificationEmail

Sends OTP verification code to user's email.

**Endpoint:** `sendVerificationEmail`

**Method:** POST

**Request Body:**
```json
{
  "email": "user@example.com"
}
```

**Response (Success):**
```json
{
  "success": true,
  "message": "تم إرسال رمز التحقق بنجاح"
}
```

**Response (Error):**
```json
{
  "success": false,
  "error": "صيغة البريد الإلكتروني غير صحيحة"
}
```

**Rate Limit:** 5 requests per minute per email

### verifyAndCreateUser

Verifies OTP code and creates user account.

**Endpoint:** `verifyAndCreateUser`

**Method:** POST

**Request Body:**
```json
{
  "email": "user@example.com",
  "code": "123456",
  "name": "User Name",
  "phone": "01012345678",
  "nationalId": "12345678901234"
}
```

**Response (Success):**
```json
{
  "success": true,
  "user": {
    "uid": "user_id",
    "email": "user@example.com",
    "name": "User Name"
  }
}
```

**Response (Error - Invalid Code):**
```json
{
  "success": false,
  "error": "رمز التحقق غير صحيح",
  "attemptsRemaining": 2
}
```

**Response (Error - Expired):**
```json
{
  "success": false,
  "error": "رمز التحقق منتهي الصلاحية"
}
```

**Response (Error - Too Many Attempts):**
```json
{
  "success": false,
  "error": "تجاوزت الحد المسموح من المحاولات"
}
```

### submitApplication

Submits university application.

**Endpoint:** `submitApplication`

**Method:** POST

**Request Body:**
```json
{
  "studentId": "student_id",
  "universityId": "university_id",
  "major": "Computer Science",
  "message": "I want to apply for this program"
}
```

**Response (Success):**
```json
{
  "success": true,
  "applicationId": "app_id",
  "message": "تم إرسال التقديم بنجاح"
}
```

**Response (Error):**
```json
{
  "success": false,
  "error": "فشل إرسال التقديم"
}
```

### verifyPayment

Verifies and approves/rejects payment.

**Endpoint:** `verifyPayment`

**Method:** POST

**Request Body:**
```json
{
  "paymentId": "payment_id",
  "approved": true
}
```

**Response (Success):**
```json
{
  "success": true,
  "message": "تم اعتماد الدفعة بنجاح"
}
```

**Response (Error):**
```json
{
  "success": false,
  "error": "فشل اعتماد الدفعة"
}
```

## Error Codes

### General Errors

| Code | Message | Description |
|------|---------|-------------|
| `invalid_request` | طلب غير صالح | Request format is invalid |
| `unauthorized` | غير مصرح | User is not authenticated |
| `forbidden` | ممنوع | User does not have permission |
| `not_found` | غير موجود | Resource not found |
| `server_error` | خطأ في الخادم | Internal server error |

### Authentication Errors

| Code | Message | Description |
|------|---------|-------------|
| `invalid_email` | صيغة البريد الإلكتروني غير صحيحة | Email format is invalid |
| `invalid_code` | رمز التحقق غير صحيح | OTP code is incorrect |
| `code_expired` | رمز التحقق منتهي الصلاحية | OTP code has expired |
| `too_many_attempts` | تجاوزت الحد المسموح من المحاولات | Too many failed attempts |
| `user_exists` | المستخدم موجود بالفعل | User already exists |
| `user_not_found` | المستخدم غير موجود | User not found |

### Rate Limiting Errors

| Code | Message | Description |
|------|---------|-------------|
| `rate-limit-exceeded` | مجاوزت الحد المسموح | Rate limit exceeded |
| `rate-limit-wait` | انتظر {seconds} ثانية | Wait before retrying |
| `too-many-requests` | محاولات كثيرة جداً اليوم | Too many requests today |

### Payment Errors

| Code | Message | Description |
|------|---------|-------------|
| `payment_not_found` | الدفعة غير موجودة | Payment not found |
| `payment_already_verified` | الدفعة معتمدة بالفعل | Payment already verified |
| `invalid_receipt` | الإيصال غير صالح | Receipt is invalid |
| `payment_failed` | فشل الدفع | Payment failed |

## Rate Limits

| Endpoint | Limit | Window |
|----------|-------|--------|
| sendVerificationEmail | 5 requests | per minute per email |
| verifyAndCreateUser | 10 requests | per minute per email |
| submitApplication | 20 requests | per minute per user |
| verifyPayment | 30 requests | per minute per admin |

## Response Format

All responses follow this format:

**Success Response:**
```json
{
  "success": true,
  "data": { ... }
}
```

**Error Response:**
```json
{
  "success": false,
  "error": "error_code",
  "message": "Error message in Arabic"
}
```

## Pagination

For paginated endpoints, use cursor-based pagination:

**Request:**
```json
{
  "pageSize": 20,
  "lastDoc": "last_document_id",
  "orderBy": "createdAt",
  "descending": true
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "items": [...],
    "nextCursor": "next_document_id",
    "hasMore": true,
    "totalCount": 100
  }
}
```

## Search

For search endpoints, use the following format:

**Request:**
```json
{
  "query": "Cairo",
  "filters": {
    "type": "public",
    "minFees": 1000,
    "maxFees": 10000
  }
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "results": [...],
    "totalCount": 25
  }
}
```

## Webhooks

### paymentVerified

Triggered when a payment is verified.

**Payload:**
```json
{
  "paymentId": "payment_id",
  "studentId": "student_id",
  "status": "paid",
  "verifiedAt": "2024-01-01T00:00:00.000Z"
}
```

### applicationSubmitted

Triggered when an application is submitted.

**Payload:**
```json
{
  "applicationId": "app_id",
  "studentId": "student_id",
  "universityId": "university_id",
  "major": "Computer Science",
  "submittedAt": "2024-01-01T00:00:00.000Z"
}
```

## SDK Integration

### Flutter

```dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Initialize Firebase
await Firebase.initializeApp();

// Send verification code
final result = await functions.httpsCallable('sendVerificationEmail').call({
  'email': 'user@example.com',
});

// Verify code and create user
final result = await functions.httpsCallable('verifyAndCreateUser').call({
  'email': 'user@example.com',
  'code': '123456',
  'name': 'User Name',
});
```

## Testing

### Local Testing

Use Firebase Functions emulator for local testing:

```bash
firebase emulators:start
```

### Test Endpoints

```bash
curl -X POST https://your-project.cloudfunctions.net/sendVerificationEmail \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com"}'
```

## Monitoring

All API calls are logged in Firebase Cloud Logging. Monitor:

- Request/response times
- Error rates
- Rate limit hits
- Authentication failures

## Support

For API support, contact:
- Email: api-support@gouni.com
- Documentation: https://docs.gouni.com
