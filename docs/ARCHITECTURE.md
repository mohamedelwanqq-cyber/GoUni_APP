# GoUni Architecture

## System Overview

GoUni is a Flutter-based mobile application with Firebase backend, designed to help Egyptian students discover universities, submit applications, and manage their university journey.

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         Flutter Application                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐               │
│  │   Screens    │  │  Services    │  │   Models     │               │
│  │              │  │              │  │              │               │
│  │ - Auth       │  │ - Analytics   │  │ - User       │               │
│  │ - Home       │  │ - Auth       │  │ - University │               │
│  │ - Universities│  │ - Cache      │  │ - Application│              │
│  │ - Payments   │  │ - Chat       │  │ - Payment    │               │
│  │ - Chat       │  │ - Payment    │  │              │               │
│  │ - Documents  │  │ - Search     │  │              │               │
│  │ - Admin      │  │ - Pagination │  │              │               │
│  └──────────────┘  └──────────────┘  └──────────────┘               │
│         │                 │                 │                         │
│         └─────────────────┴─────────────────┘                         │
│                           │                                           │
│                    ┌──────▼──────┐                                    │
│                    │  GoRouter   │                                    │
│                    └──────┬──────┘                                    │
│                           │                                           │
└───────────────────────────┼───────────────────────────────────────────┘
                            │
                    ┌───────▼────────┐
                    │  Firebase SDK  │
                    └───────┬────────┘
                            │
        ┌───────────────────┼───────────────────┐
        │                   │                   │
┌───────▼────────┐  ┌───────▼────────┐  ┌───────▼────────┐
│   Firestore    │  │  Firebase Auth │  │ Cloud Functions│
│                │  │                │  │                │
│ - users        │  │ - Email/OTP    │  │ - sendOTP      │
│ - universities │  │ - Email/Pass   │  │ - verifyOTP     │
│ - applications │  │                │  │ - submitApp     │
│ - payments     │  │                │  │ - verifyPayment │
│ - chats        │  │                │  │ - rateLimit    │
└────────────────┘  └────────────────┘  └────────────────┘
                            │
                    ┌───────▼────────┐
                    │  Cloudinary    │
                    │  (Images)      │
                    └────────────────┘
```

## Design Patterns

### Service Locator Pattern
Services are implemented as singletons for easy access throughout the app:

```dart
class AnalyticsService {
  AnalyticsService._();
  static final AnalyticsService instance = AnalyticsService._();
}
```

### Repository Pattern
Data access is abstracted through service classes:

```dart
class UniversityService {
  Future<List<University>> getUniversities() async {
    // Data access logic
  }
}
```

### Observer Pattern
Stream-based data flow for real-time updates:

```dart
Stream<QuerySnapshot> watchPayments(String uid) {
  return _db.collection('payments').where('studentId', isEqualTo: uid).snapshots();
}
```

## Data Flow

### Authentication Flow

```mermaid
sequenceDiagram
    participant User
    participant Flutter
    participant Firebase Auth
    participant Firestore
    participant Cloud Functions

    User->>Flutter: Enter email
    Flutter->>Cloud Functions: sendVerificationEmail(email)
    Cloud Functions->>Firestore: Create verification code
    Cloud Functions->>User: Send OTP via email
    User->>Flutter: Enter OTP
    Flutter->>Cloud Functions: verifyAndCreateUser(code)
    Cloud Functions->>Firestore: Verify code
    Cloud Functions->>Firebase Auth: Create user
    Cloud Functions->>Firestore: Create user document
    Cloud Functions->>Flutter: Return user data
    Flutter->>User: Show success
```

### Application Submission Flow

```mermaid
sequenceDiagram
    participant User
    participant Flutter
    participant Firestore
    participant Cloud Functions
    participant Admin

    User->>Flutter: Submit application
    Flutter->>Firestore: Create application
    Flutter->>Firestore: Create payment
    Flutter->>Firestore: Create request
    Firestore->>Admin: Notify new request
    Admin->>Firestore: Review application
    Admin->>Firestore: Update status
    Firestore->>Flutter: Real-time update
    Flutter->>User: Show status
```

### Payment Flow

```mermaid
sequenceDiagram
    participant User
    participant Flutter
    participant Firestore
    participant Cloud Functions
    participant Admin

    User->>Flutter: Pay now
    Flutter->>Flutter: Show payment methods
    User->>Flutter: Select method & submit
    Flutter->>Firestore: Update payment status
    Firestore->>Admin: Notify pending payment
    Admin->>Firestore: Review payment
    Admin->>Firestore: Approve/reject
    Firestore->>Flutter: Real-time update
    Flutter->>User: Show result
```

## Component Relationships

### Core Components

- **app.dart**: Root widget with theme and router configuration
- **main.dart**: Entry point, Firebase initialization
- **gouni_screens.dart**: Main screens (legacy, migrating to features)

### Feature Components

- **features/auth/**: Authentication screens and logic
- **features/home/**: Home screen and dashboard
- **features/universities/**: University browsing and details
- **features/payments/**: Payment processing
- **features/chat/**: Real-time chat
- **features/documents/**: Document management
- **features/admin/**: Admin dashboard

### Service Components

- **services/analytics_service.dart**: Firebase Analytics integration
- **services/auth_service.dart**: Authentication logic
- **services/cache_service.dart**: Local caching with GetStorage
- **services/search_service.dart**: Search functionality
- **services/pagination_service.dart**: Cursor-based pagination
- **services/chat_service.dart**: Chat logic
- **services/payment_service.dart**: Payment processing

## State Management

### Riverpod

State is managed using Riverpod providers:

```dart
final userProvider = StreamProvider.autoDispose<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});
```

### Stream-based Updates

Real-time data using Firestore streams:

```dart
StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance.collection('payments').snapshots(),
  builder: (context, snapshot) {
    // Build UI based on data
  },
)
```

## Navigation

### GoRouter

Navigation is handled using GoRouter with named routes:

```dart
GoRoute(
  path: AppRoutes.login,
  builder: (_, __) => const LoginScreen(),
),
```

### Route Structure

- `/` - Splash screen
- `/login` - Login screen
- `/verify-code` - OTP verification
- `/complete-profile` - Profile completion
- `/student` - Student dashboard
- `/admin` - Admin dashboard
- `/payments` - Payments screen

## Caching Strategy

### Cache Tiers

1. **Memory Cache**: In-memory for frequently accessed data
2. **Local Cache**: GetStorage for offline support
3. **Server Cache**: Firestore with TTL

### Cache Expiry

- Universities: 1 hour
- User Profile: 30 minutes
- Search Results: 15 minutes
- Application Templates: 1 hour

## Performance Optimization

### Pagination

Cursor-based pagination for large datasets:

```dart
Future<PagedResult<T>> getPage({
  required String collection,
  int pageSize = 20,
  DocumentSnapshot? lastDoc,
})
```

### Lazy Loading

Images and data loaded on demand:

```dart
ListView.builder(
  itemBuilder: (context, index) {
    return _buildItem(index);
  },
)
```

### Debouncing

Search queries debounced to reduce API calls:

```dart
Timer? _debounce;
void _onSearchChanged(String query) {
  _debounce?.cancel();
  _debounce = Timer(Duration(milliseconds: 500), () {
    _performSearch(query);
  });
}
```

## Security

### Authentication

- Firebase Auth for user authentication
- OTP verification for secure access
- Session management with token refresh

### Data Security

- Firestore Security Rules for access control
- Encrypted data in transit (HTTPS)
- No sensitive data in logs
- Input validation on all endpoints

### Rate Limiting

- 5 requests per minute per email
- Sliding window algorithm
- Persistent storage in Firestore
- Auto-cleanup of old entries

## Error Handling

### Global Error Handler

```dart
void main() {
  FlutterError.onError = (details) {
    // Log error
    AnalyticsService.instance.logError(details.exception);
  };
  runApp(MyApp());
}
```

### User-Friendly Messages

All error messages in Arabic:

```dart
SnackBar(
  content: Text(app.t('فشل الاتصال', 'Connection failed')),
)
```

## Monitoring

### Firebase Analytics

Track user actions and app events:

```dart
AnalyticsService.instance.logOtpRequestSent(
  email: email,
  platform: 'Web',
);
```

### Performance Monitoring

Track app performance metrics:

```dart
final stopwatch = Stopwatch()..start();
// Perform operation
stopwatch.stop();
AnalyticsService.instance.logPerformance(operation, stopwatch.elapsedMilliseconds);
```

## Scalability

### Horizontal Scaling

- Cloud Functions auto-scale based on demand
- Firestore handles millions of documents
- CDN for static assets

### Vertical Scaling

- Optimize database queries
- Use composite indexes
- Cache frequently accessed data

## Deployment

### Web Deployment

```bash
flutter build web
firebase deploy --only hosting
```

### Mobile Deployment

```bash
flutter build apk --release
flutter build ios --release
```

### Cloud Functions Deployment

```bash
firebase deploy --only functions
```

## Monorepo Layout

| Path | Purpose |
|------|---------|
| `lib/main.dart` | Bootstrap (Firebase init) |
| `lib/app.dart` | Riverpod + GoRouter root |
| `lib/gouni_screens.dart` | UI screens (migrating to `lib/features/*`) |
| `lib/core/` | Constants, router, l10n |
| `lib/services/` | Firestore services (chat, analytics, cache, etc.) |
| `lib/features/` | Feature-based organization |
| `backend/` | Express API + PostgreSQL (legacy) |
| `admin/` | Next.js admin dashboard (legacy) |
| `functions/` | Cloud Functions |
| `firestore.rules` | Client security rules |
| `docs/` | Documentation |

## Migration Status

1. ✅ Firebase Auth + Firestore (primary)
2. ✅ GoRouter + Riverpod shell
3. ✅ Feature-based organization
4. ✅ Analytics integration
5. ✅ Caching service
6. ✅ Search service
7. ✅ Pagination service
8. ✅ Rate limiting
9. 🔲 Extract remaining features from `gouni_screens.dart`
10. 🔲 Phone OTP auth UI
11. 🔲 Connect Flutter to backend API (if needed)
12. 🔲 Admin Next.js full modules

## Future Improvements

- Implement offline-first architecture
- Add push notifications
- Implement real-time collaboration
- Add machine learning for university recommendations
- Implement advanced analytics dashboard

