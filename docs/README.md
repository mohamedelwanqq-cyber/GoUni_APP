# GoUni - Student University Registration App

## 📱 Project Overview

GoUni is a comprehensive Flutter-based mobile application that helps Egyptian students discover universities, apply for programs, and manage their university applications. The app provides a seamless experience for students to browse universities, submit applications, track payments, and communicate with the GoUni office.

## ✨ Features

### For Students
- **University Discovery**: Browse and search universities across Egypt (Private, National, International)
- **Program Information**: View detailed information about majors, tuition fees, and admission requirements
- **Application Management**: Submit and track university applications
- **Payment Processing**: Secure payment integration with Vodafone Cash, InstaPay, and Fawry
- **Document Management**: Upload and manage required documents
- **Real-time Chat**: Communicate with GoUni office staff
- **Profile Management**: Complete and update student profile

### For Admins
- **Student Management**: View and manage student profiles
- **Application Review**: Review and approve/reject applications
- **Payment Verification**: Verify and approve payment submissions
- **Team Management**: Manage admin team members
- **Content Management**: Manage universities, programs, and content
- **Analytics Dashboard**: View application statistics and metrics

## 🛠 Tech Stack

### Frontend
- **Framework**: Flutter (Web, Android, iOS)
- **State Management**: Riverpod
- **Navigation**: GoRouter
- **UI Components**: Custom design system with Material Design
- **Localization**: Arabic/English support

### Backend
- **Database**: Firestore (NoSQL)
- **Authentication**: Firebase Auth (Email/OTP, Email/Password)
- **Cloud Functions**: Serverless functions for business logic
- **Storage**: Firebase Storage for documents and images
- **Hosting**: Firebase Hosting (Web version)

### Third-party Services
- **Cloudinary**: Image and document storage
- **Firebase Analytics**: User behavior tracking

## 🏗 Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         Flutter App                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │   Screens    │  │  Services    │  │   Models     │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
│         │                 │                 │                 │
│         └─────────────────┴─────────────────┘                 │
│                           │                                   │
│                    ┌──────▼──────┐                            │
│                    │  GoRouter   │                            │
│                    └──────┬──────┘                            │
│                           │                                   │
└───────────────────────────┼───────────────────────────────────┘
                            │
                    ┌───────▼────────┐
                    │  Firebase SDK  │
                    └───────┬────────┘
                            │
        ┌───────────────────┼───────────────────┐
        │                   │                   │
┌───────▼────────┐  ┌───────▼────────┐  ┌───────▼────────┐
│   Firestore    │  │  Firebase Auth │  │ Cloud Functions│
└────────────────┘  └────────────────┘  └────────────────┘
```

## 📁 Project Structure

```
lib/
├── core/
│   ├── auth/              # Authentication logic
│   ├── constants/         # App constants (colors, links, etc.)
│   ├── l10n/              # Localization (Arabic/English)
│   ├── navigation/        # Navigation utilities
│   ├── router/            # Route configuration
│   ├── theme/             # App theming
│   └── utils/             # Utility functions
├── features/
│   ├── admin/             # Admin screens
│   ├── auth/              # Authentication screens
│   ├── chat/              # Chat functionality
│   ├── documents/         # Document management
│   ├── home/              # Home screen
│   ├── marketing/         # Marketing screens
│   ├── office/            # Office screens
│   ├── packages/          # Package management
│   ├── payments/          # Payment processing
│   └── universities/      # University browsing
├── models/                # Data models
├── screens/               # Legacy screens
├── services/              # Business logic services
│   ├── analytics_service.dart
│   ├── auth_service.dart
│   ├── cache_service.dart
│   ├── chat_service.dart
│   ├── email_otp_service.dart
│   ├── payment_service.dart
│   ├── pagination_service.dart
│   ├── search_service.dart
│   └── ...
├── shared/                # Shared widgets and utilities
│   ├── widgets/           # Reusable widgets
│   └── ...
├── app.dart               # Root widget
├── firebase_options.dart  # Firebase configuration
├── gouni_screens.dart      # Main screens
└── main.dart              # Entry point

functions/
├── index.js               # Cloud Functions entry point
├── rateLimit.js           # Rate limiting service
└── scripts/               # Utility scripts

test/
├── services/              # Service tests
└── fixtures/              # Test data

docs/
├── README.md              # This file
├── API_DOCUMENTATION.md   # API documentation
├── SETUP_GUIDE.md         # Setup instructions
└── ARCHITECTURE.md        # Architecture details
```

## 🚀 Installation

### Prerequisites

- Flutter SDK (>= 3.0.0)
- Dart SDK (>= 3.0.0)
- Node.js (>= 16.0.0)
- Firebase CLI
- Git

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-repo/gouni-app.git
   cd gouni-app
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Install Firebase CLI**
   ```bash
   npm install -g firebase-tools
   firebase login
   ```

4. **Initialize Firebase**
   ```bash
   firebase init
   ```

5. **Configure Firebase**
   - Copy `firebase_options.dart` from Firebase Console
   - Update `firebase.json` with your project configuration

6. **Install Cloud Functions dependencies**
   ```bash
   cd functions
   npm install
   cd ..
   ```

7. **Run the app**
   ```bash
   flutter run -d chrome  # For web
   flutter run            # For connected device
   ```

## 🎯 Quick Start

### For Students

1. **Sign Up**: Register with email and OTP
2. **Complete Profile**: Fill in personal information
3. **Browse Universities**: Explore universities and programs
4. **Apply**: Submit applications to desired universities
5. **Track Progress**: Monitor application status and payments

### For Admins

1. **Login**: Sign in with admin credentials
2. **Review Applications**: Approve or reject student applications
3. **Verify Payments**: Review and approve payment submissions
4. **Manage Content**: Update university and program information
5. **Communicate**: Chat with students

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For support, contact:
- Email: support@gouni.com
- Phone: +20 100 456 4067
- WhatsApp: +20 102 824 1002

## 🔗 Links

- **Website**: https://gouni.com
- **Blog**: https://gouni-1081457044028.europe-west2.run.app/
- **Firebase Console**: https://console.firebase.google.com/

## 📊 Analytics

The app uses Firebase Analytics to track:
- User registration
- OTP verification
- Application submissions
- Payment processing
- Screen views

All analytics data is collected in compliance with GDPR regulations.

## 🔒 Security

- All data is encrypted in transit and at rest
- OTP verification for secure authentication
- Rate limiting to prevent abuse
- Input validation on all endpoints
- No sensitive data in logs

## 📝 Notes

- The app supports both Arabic and English languages
- All error messages are in Arabic for better user experience
- The app is optimized for performance with caching and pagination
- Cloud Functions are optimized for production use
