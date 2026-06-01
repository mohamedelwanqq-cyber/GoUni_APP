# GoUni - Firestore Setup Guide

This document provides complete setup instructions for Firebase Firestore, including collections, indexes, security rules, and sample data.

---

## Required Collections

### 1. users
**Purpose:** Store user profiles and authentication data
**Fields:**
- `email` (string) - User email
- `name` (string) - User full name
- `role` (string) - 'student' or 'admin'
- `adminRole` (string) - 'super', 'agent', or 'staff' (for admins only)
- `phone` (string) - Phone number in E164 format
- `nationalId` (string) - National ID (14 digits)
- `score` (number) - High school score
- `governorate` (string) - Egypt governorate
- `city` (string) - Egypt city
- `profileComplete` (boolean) - Profile completion status
- `hasPassword` (boolean) - Whether password is set
- `createdAt` (timestamp) - Account creation time
- `updatedAt` (timestamp) - Last update time
- `photoUrl` (string) - Profile photo URL

**Sample Data:**
```javascript
{
  email: "student@example.com",
  name: "Ahmed Mohamed",
  role: "student",
  phone: "+201234567890",
  nationalId: "12345678901234",
  score: 95,
  governorate: "Cairo",
  city: "Nasr City",
  profileComplete: true,
  hasPassword: true,
  createdAt: FieldValue.serverTimestamp(),
  updatedAt: FieldValue.serverTimestamp()
}
```

---

### 2. phone_registry
**Purpose:** Prevent duplicate phone number registrations
**Fields:**
- `userId` (string) - User ID
- `phone` (string) - Phone number in E164 format
- `createdAt` (timestamp) - Registration time
- `updatedAt` (timestamp) - Last update time

**Sample Data:**
```javascript
{
  userId: "user123",
  phone: "+201234567890",
  createdAt: FieldValue.serverTimestamp(),
  updatedAt: FieldValue.serverTimestamp()
}
```

---

### 3. email_registry
**Purpose:** Prevent duplicate email registrations
**Fields:**
- `userId` (string) - User ID
- `email` (string) - User email
- `createdAt` (timestamp) - Registration time
- `updatedAt` (timestamp) - Last update time

**Sample Data:**
```javascript
{
  userId: "user123",
  email: "student@example.com",
  createdAt: FieldValue.serverTimestamp(),
  updatedAt: FieldValue.serverTimestamp()
}
```

---

### 4. national_id_registry
**Purpose:** Prevent duplicate national ID registrations
**Fields:**
- `userId` (string) - User ID
- `nationalId` (string) - National ID (14 digits)
- `createdAt` (timestamp) - Registration time
- `updatedAt` (timestamp) - Last update time

**Sample Data:**
```javascript
{
  userId: "user123",
  nationalId: "12345678901234",
  createdAt: FieldValue.serverTimestamp(),
  updatedAt: FieldValue.serverTimestamp()
}
```

---

### 5. applications
**Purpose:** Store student university applications
**Fields:**
- `studentId` (string) - Student user ID
- `universityId` (string) - University ID
- `universityName` (string) - University name
- `majorId` (string) - Major ID
- `majorName` (string) - Major name
- `status` (string) - 'pending', 'submitted', 'approved', 'rejected'
- `completion` (number) - Application completion percentage (0-100)
- `createdAt` (timestamp) - Application creation time
- `updatedAt` (timestamp) - Last update time

**Sample Data:**
```javascript
{
  studentId: "student123",
  universityId: "uni123",
  universityName: "Cairo University",
  majorId: "major123",
  majorName: "Computer Science",
  status: "pending",
  completion: 50,
  createdAt: FieldValue.serverTimestamp(),
  updatedAt: FieldValue.serverTimestamp()
}
```

---

### 6. documents
**Purpose:** Store student uploaded documents
**Fields:**
- `studentId` (string) - Student user ID
- `applicationId` (string) - Application ID
- `documentType` (string) - Document type (e.g., 'national_id', 'high_school_certificate')
- `fileUrl` (string) - File URL in Firebase Storage
- `cloudinaryPublicId` (string) - Cloudinary public ID
- `status` (string) - 'missing', 'uploaded', 'verified', 'rejected'
- `uploadedAt` (timestamp) - Upload time

**Sample Data:**
```javascript
{
  studentId: "student123",
  applicationId: "app123",
  documentType: "national_id",
  fileUrl: "https://storage.googleapis.com/...",
  status: "uploaded",
  uploadedAt: FieldValue.serverTimestamp()
}
```

---

### 7. payments
**Purpose:** Store student payment records
**Fields:**
- `studentId` (string) - Student user ID
- `applicationId` (string) - Application ID
- `label` (string) - Payment label
- `amount` (number) - Payment amount in EGP
- `paymentMethod` (string) - Payment method (e.g., 'fawry', 'instapay', 'vodafone_cash')
- `paymentReference` (string) - Payment reference number
- `receiptUrl` (string) - Receipt image URL
- `receiptCloudinaryId` (string) - Cloudinary public ID
- `status` (string) - 'pending', 'pending_verification', 'paid', 'rejected'
- `submittedAt` (timestamp) - Submission time

**Sample Data:**
```javascript
{
  studentId: "student123",
  applicationId: "app123",
  label: "Application Fee",
  amount: 500,
  paymentMethod: "fawry",
  paymentReference: "REF123456",
  receiptUrl: "https://storage.googleapis.com/...",
  status: "pending_verification",
  submittedAt: FieldValue.serverTimestamp()
}
```

---

### 8. universities
**Purpose:** Store university information
**Fields:**
- `name` (string) - University name (Arabic)
- `nameAr` (string) - University name (Arabic)
- `nameEn` (string) - University name (English)
- `city` (string) - City (Arabic)
- `cityAr` (string) - City (Arabic)
- `cityEn` (string) - City (English)
- `country` (string) - Country (Arabic)
- `countryAr` (string) - Country (Arabic)
- `countryEn` (string) - Country (English)
- `description` (string) - Description (Arabic)
- `descriptionAr` (string) - Description (Arabic)
- `descriptionEn` (string) - Description (English)
- `type` (string) - 'خاصة', 'أهلية', or 'دولية'
- `website` (string) - Website URL
- `serviceFee` (number) - Service fee in EGP
- `logoUrl` (string) - Logo image URL
- `coverUrl` (string) - Cover image URL
- `majors` (array) - List of majors
- `active` (boolean) - Active status
- `emoji` (string) - Emoji icon
- `createdAt` (timestamp) - Creation time
- `updatedAt` (timestamp) - Last update time

**Sample Data:**
```javascript
{
  nameAr: "جامعة القاهرة",
  nameEn: "Cairo University",
  cityAr: "القاهرة",
  cityEn: "Cairo",
  countryAr: "مصر",
  countryEn: "Egypt",
  descriptionAr: "جامعة حكومية مرموقة",
  descriptionEn: "Prestigious public university",
  type: "أهلية",
  website: "https://cu.edu.eg",
  serviceFee: 500,
  logoUrl: "https://storage.googleapis.com/...",
  coverUrl: "https://storage.googleapis.com/...",
  majors: [
    {
      nameAr: "علوم الحاسب",
      nameEn: "Computer Science",
      fees: 15000,
      serviceFee: 500,
      minScore: 90
    }
  ],
  active: true,
  emoji: "🏛️",
  createdAt: FieldValue.serverTimestamp(),
  updatedAt: FieldValue.serverTimestamp()
}
```

---

### 9. chats
**Purpose:** Store chat messages
**Fields:**
- `threadId` (string) - Thread ID
- `senderId` (string) - Sender user ID
- `senderType` (string) - 'student' or 'admin'
- `message` (string) - Message content
- `timestamp` (timestamp) - Message time

**Sample Data:**
```javascript
{
  threadId: "thread123",
  senderId: "student123",
  senderType: "student",
  message: "Hello, I have a question",
  timestamp: FieldValue.serverTimestamp()
}
```

---

### 10. threads
**Purpose:** Store chat threads
**Fields:**
- `studentId` (string) - Student user ID
- `lastMessage` (string) - Last message
- `lastMessageAt` (timestamp) - Last message time
- `unreadCount` (number) - Unread message count

**Sample Data:**
```javascript
{
  studentId: "student123",
  lastMessage: "Hello",
  lastMessageAt: FieldValue.serverTimestamp(),
  unreadCount: 1
}
```

---

### 11. urgent_requests
**Purpose:** Store urgent student requests
**Fields:**
- `studentId` (string) - Student user ID
- `studentName` (string) - Student name
- `message` (string) - Urgent message
- `status` (string) - 'pending' or 'handled'
- `read` (boolean) - Read status
- `createdAt` (timestamp) - Request time
- `handledAt` (timestamp) - Handling time

**Sample Data:**
```javascript
{
  studentId: "student123",
  studentName: "Ahmed Mohamed",
  message: "I need urgent help with my application",
  status: "pending",
  read: false,
  createdAt: FieldValue.serverTimestamp()
}
```

---

### 12. reviews
**Purpose:** Store university reviews
**Fields:**
- `studentId` (string) - Student user ID
- `universityId` (string) - University ID
- `rating` (number) - Rating (1-5)
- `comment` (string) - Review comment
- `createdAt` (timestamp) - Review time

**Sample Data:**
```javascript
{
  studentId: "student123",
  universityId: "uni123",
  rating: 5,
  comment: "Great university!",
  createdAt: FieldValue.serverTimestamp()
}
```

---

### 13. application_requests
**Purpose:** Store student application requests for admin review
**Fields:**
- `studentId` (string) - Student user ID
- `applicationId` (string) - Application ID
- `status` (string) - 'new', 'seen', 'assigned'
- `assignedTo` (string) - Admin user ID
- `assignedToName` (string) - Admin name
- `assignedAt` (timestamp) - Assignment time
- `seenAt` (timestamp) - Seen time
- `seenBy` (string) - Admin user ID who saw it
- `createdAt` (timestamp) - Request time

**Sample Data:**
```javascript
{
  studentId: "student123",
  applicationId: "app123",
  status: "new",
  createdAt: FieldValue.serverTimestamp()
}
```

---

### 14. announcements
**Purpose:** Store admin announcements
**Fields:**
- `title` (string) - Announcement title
- `content` (string) - Announcement content
- `active` (boolean) - Active status
- `createdAt` (timestamp) - Creation time
- `updatedAt` (timestamp) - Last update time

**Sample Data:**
```javascript
{
  title: "Important Update",
  content: "Application deadline extended",
  active: true,
  createdAt: FieldValue.serverTimestamp(),
  updatedAt: FieldValue.serverTimestamp()
}
```

---

### 15. events
**Purpose:** Store events
**Fields:**
- `title` (string) - Event title
- `description` (string) - Event description
- `date` (timestamp) - Event date
- `location` (string) - Event location
- `active` (boolean) - Active status

**Sample Data:**
```javascript
{
  title: "Open Day",
  description: "University open day event",
  date: Timestamp.fromDate(new Date("2026-06-01")),
  location: "Cairo University",
  active: true
}
```

---

### 16. faq_items
**Purpose:** Store FAQ items
**Fields:**
- `question` (string) - FAQ question
- `answer` (string) - FAQ answer
- `category` (string) - FAQ category
- `active` (boolean) - Active status

**Sample Data:**
```javascript
{
  question: "How to apply?",
  answer: "Fill out the application form",
  category: "General",
  active: true
}
```

---

### 17. user_notifications
**Purpose:** Store user notifications
**Fields:**
- `userId` (string) - User ID
- `title` (string) - Notification title
- `body` (string) - Notification body
- `read` (boolean) - Read status
- `createdAt` (timestamp) - Creation time

**Sample Data:**
```javascript
{
  userId: "student123",
  title: "Application Approved",
  body: "Your application has been approved",
  read: false,
  createdAt: FieldValue.serverTimestamp()
}
```

---

### 18. app_packages
**Purpose:** Store service packages
**Fields:**
- `id` (string) - Package ID
- `nameAr` (string) - Package name (Arabic)
- `nameEn` (string) - Package name (English)
- `priceLabelAr` (string) - Price label (Arabic)
- `priceLabelEn` (string) - Price label (English)
- `priceAmount` (number) - Price amount in EGP
- `featured` (boolean) - Featured status
- `featuresAr` (array) - Features (Arabic)
- `featuresEn` (array) - Features (English)
- `iconEmoji` (string) - Icon emoji
- `imageUrl` (string) - Package image URL
- `sortOrder` (number) - Sort order

**Sample Data:**
```javascript
{
  id: "basic",
  nameAr: "الاستشارة الأساسية",
  nameEn: "Basic consultation",
  priceAmount: 499,
  featured: false,
  featuresAr: ["توجيه جامعي أساسي", "توصيات جامعية"],
  featuresEn: ["Essential university guidance", "University recommendations"],
  iconEmoji: "💬",
  imageUrl: "https://storage.googleapis.com/...",
  sortOrder: 0
}
```

---

### 19. email_otp_sessions
**Purpose:** Store OTP sessions (Email)
**Fields:**
- `email` (string) - User email
- `codeHash` (string) - Hashed OTP code
- `attempts` (number) - Verification attempts
- `sentAt` (timestamp) - Send time
- `expiresAt` (timestamp) - Expiration time

**Sample Data:**
```javascript
{
  email: "student@example.com",
  codeHash: "a1b2c3d4e5f6...",
  attempts: 0,
  sentAt: FieldValue.serverTimestamp(),
  expiresAt: Timestamp.fromMillis(Date.now() + 600000)
}
```

---

### 21. rate_limits
**Purpose:** Store rate limit data
**Fields:**
- `identifier` (string) - Rate limit identifier (e.g., user ID, IP)
- `requests` (array) - Array of request timestamps
- `windowStart` (timestamp) - Window start time
- `count` (number) - Request count

**Sample Data:**
```javascript
{
  identifier: "user123",
  requests: [Timestamp.fromMillis(Date.now() - 1000)],
  windowStart: FieldValue.serverTimestamp(),
  count: 1
}
```

---

## Required Indexes

### Composite Indexes:

1. **applications collection:**
   - Fields: `studentId` (ascending), `createdAt` (descending)
   - Purpose: Query student applications sorted by date

2. **payments collection:**
   - Fields: `status` (ascending), `submittedAt` (descending)
   - Purpose: Query pending payments sorted by date

3. **application_requests collection:**
   - Fields: `assignedTo` (ascending), `status` (ascending), `createdAt` (descending)
   - Purpose: Query assigned requests

4. **urgent_requests collection:**
   - Fields: `status` (ascending), `createdAt` (descending)
   - Purpose: Query pending urgent requests

---

## Security Rules

The security rules are defined in `firestore.rules`. Key points:

- All collections require authentication
- Admin users have full access
- Students can only access their own data
- Public read access for universities and packages
- OTP sessions are server-side only (no client access)

---

## Environment Variables

### Required for Cloud Functions:

#### SMTP (Email OTP):
- `SMTP_HOST` - SMTP server host
- `SMTP_USER` - SMTP username
- `SMTP_PASS` - SMTP password
- `SMTP_PORT` - SMTP port (default: 587)
- `SMTP_SECURE` - Use SSL (default: false)
- `SMTP_FROM` - From email address

#### Firebase:
- `GOOGLE_APPLICATION_CREDENTIALS` - Path to service-account.json
- `FUNCTIONS_EMULATOR` - Set to "true" for emulator mode

---

## Setup Instructions

### 1. Create Collections in Firestore:
```bash
# Use Firebase Console or CLI
firebase firestore:create-collections
```

### 2. Create Indexes:
```bash
# Use Firebase Console > Indexes
# Or deploy via CLI
firebase deploy --only firestore:indexes
```

### 3. Deploy Security Rules:
```bash
firebase deploy --only firestore:rules
```

### 4. Set Environment Variables:
```bash
# For local development
# Create functions/.env file
# Add all required variables

# For production
# Use Firebase secrets
firebase functions:secrets:set SMTP_HOST
firebase functions:secrets:set SMTP_USER
# ... etc
```

### 5. Deploy Cloud Functions:
```bash
firebase deploy --only functions
```

---

## Testing

### Test OTP Flow:
1. Request OTP via WhatsApp/Email
2. Verify OTP code
3. Check user creation in Firestore

### Test Admin Functions:
1. Create admin user via Firebase Console
2. Test adminUpdateStudent function
3. Verify permissions

### Test Rate Limiting:
1. Send multiple OTP requests
2. Verify rate limit enforcement

---

## Troubleshooting

### Common Issues:

1. **Permission Denied:**
   - Check user authentication
   - Verify role in users collection
   - Check Firestore Rules

2. **OTP Not Sending:**
   - Verify SMTP credentials
   - Check service-account.json
   - Check Cloud Functions logs

3. **Rate Limit Not Working:**
   - Verify rate_limits collection exists
   - Check rateLimit.js implementation
   - Verify Firestore Rules for rate_limits

---

## Support

For issues or questions:
- Check Firebase Console logs
- Review Cloud Functions logs
- Verify Firestore Rules
- Check environment variables
