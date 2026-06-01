# 🔥 Firebase Checklist - تحقق من الإعدادات الأساسية

## ✅ قائمة التحقق من Firebase

### 1️⃣ Firebase Project Configuration

- [ ] Project ID: `gouni-app-e58f5` ✅ (موجود في firebase_options.dart)
- [ ] Firebase Console accessible: https://console.firebase.google.com
- [ ] Firestore Database created
- [ ] Authentication enabled
- [ ] Web app registered

**تحقق من:**
```bash
# افتح firebase_options.dart
type lib\firebase_options.dart

# يجب أن تجد:
# - apiKey: 'AIzaSyAJ0Qx5tyk5Ex0Rz5EDvto2pF7LWuPqGd4'
# - projectId: 'gouni-app-e58f5'
# - authDomain: 'gouni-app-e58f5.firebaseapp.com'
```

---

### 2️⃣ Firestore Database Status

**اذهب إلى Firebase Console:**

```
1. https://console.firebase.google.com
2. اختر المشروع: gouni-app-e58f5
3. اذهب إلى Firestore Database
```

**تحقق من:**
- [ ] Database موجود
- [ ] Mode: Cloud Firestore (ليس Realtime)
- [ ] Location: متنطقة واحدة (مثل us-central1)
- [ ] Status: Active (أخضر)

---

### 3️⃣ Firestore Security Rules

**المشكلة الشائعة:** Firestore Rules تحظر الكتابة

**اذهب إلى:**
```
Firebase Console > Firestore Database > Rules
```

**القواعس الحالية يجب أن تكون:**

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // السماح بالقراءة والكتابة للجميع (للتطوير فقط!)
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

**إذا كانت مختلفة:**

1. **اضغط على Edit Rules**
2. **استبدل بـ القواعس أعلاه**
3. **اضغط Publish**
4. **انتظر 30 ثانية**

**⚠️ تحذير:** هذه القواعس غير آمنة للإنتاج!

---

### 4️⃣ Firestore Collections

**يجب أن تكون هذه Collections موجودة:**

#### Collection: `users`
```
- documents: { user_id: { name, email, phone, ... } }
```

#### Collection: `registry` أو `phoneRegistry`
```
- documents: { phone: { uid }, nationalId: { uid } }
```

#### Collection: `applications`
```
- documents: { app_id: { studentId, status, ... } }
```

**تحقق من:**
```
Firebase Console > Firestore Database > Collections
```

**إذا Collections ناقصة:**
- ✅ لا تقلق - سيتم إنشاؤها تلقائياً عند الحفظ الأول
- ✅ التطبيق سيُنشئ Documents تلقائياً

---

### 5️⃣ Firebase Authentication

**اذهب إلى:**
```
Firebase Console > Authentication > Users
```

**تحقق من:**
- [ ] هل يوجد user مع البريد الإلكتروني الخاص بك؟
- [ ] Status: Enabled
- [ ] Email verified: Yes (إذا أمكن)

**إذا كان هناك مشكلة:**

```dart
// في main.dart، تحقق من:
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform
);

// على Web، يجب أن تكون:
if (kIsWeb) {
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
}
```

---

### 6️⃣ Web App Configuration

**في Firebase Console:**

```
Project Settings > Your apps > Web app
```

**يجب أن تجد:**
```
{
  "apiKey": "AIzaSyAJ0Qx5tyk5Ex0Rz5EDvto2pF7LWuPqGd4",
  "authDomain": "gouni-app-e58f5.firebaseapp.com",
  "projectId": "gouni-app-e58f5",
  "storageBucket": "gouni-app-e58f5.firebasestorage.app",
  "messagingSenderId": "268403553825",
  "appId": "1:268403553825:web:89e24dbc5f718424779560",
  "measurementId": "G-7ETK3EHWQ7"
}
```

**مقارنة مع firebase_options.dart:**
```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'AIzaSyAJ0Qx5tyk5Ex0Rz5EDvto2pF7LWuPqGd4', // ✅
  appId: '1:268403553825:web:89e24dbc5f718424779560', // ✅
  messagingSenderId: '268403553825', // ✅
  projectId: 'gouni-app-e58f5', // ✅
  authDomain: 'gouni-app-e58f5.firebaseapp.com', // ✅
  storageBucket: 'gouni-app-e58f5.firebasestorage.app', // ✅
  measurementId: 'G-7ETK3EHWQ7', // ✅
);
```

---

### 7️⃣ CORS Settings (للـ Web)

**قد تحتاج إلى:**

1. **في Firebase Console:**
   - Settings > Authorized domains
   - أضف: `localhost:*`
   - أضف: `127.0.0.1:*`

2. **في localhost تطوير:**
   - يجب أن تكون مسموحة بـ default

---

### 8️⃣ Real-time Database (إذا كانت موجودة)

**إذا كانت لديك Realtime Database:**

```
Firebase Console > Realtime Database
```

**تأكد من:**
- [ ] Database موجود
- [ ] Security Rules سمح بالقراءة والكتابة
- [ ] Status: Online

```json
{
  "rules": {
    ".read": true,
    ".write": true
  }
}
```

---

## 🧪 اختبر الاتصال بـ Firebase

### في Flutter DevTools Console:

```dart
// اختبر Firebase initialization
import 'package:firebase_core/firebase_core.dart';

void testFirebase() async {
  try {
    print('Testing Firebase initialization...');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
    
    // اختبر Firestore connection
    final db = FirebaseFirestore.instance;
    final snapshot = await db.collection('users').limit(1).get();
    print('✅ Firestore connection successful');
    print('   Found ${snapshot.docs.length} documents');
    
  } catch (e) {
    print('❌ Firebase error: $e');
  }
}
```

---

## 🐛 مشاكل شائعة وحلولها:

### ❌ Problem: "Permission denied for 'create' on 'users'"

**الحل:**
```
اذهب إلى Firebase Console > Firestore > Rules

استبدل بـ:
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

---

### ❌ Problem: "CORS error"

**الحل:**
```
1. Firebase Console > Settings > Authorized domains
2. أضف: localhost:*
3. أضف: 127.0.0.1:*
4. أضف: yourdomain.com (للإنتاج)
```

---

### ❌ Problem: "Firebase is not initialized"

**الحل:**
```dart
// في main.dart، تأكد من:
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // هذا يجب أن يكون أول شيء بعد ensureInitialized
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}
```

---

### ❌ Problem: "User not found in registry"

**السبب:** Collections registry ناقصة

**الحل:**
```dart
// التطبيق يجب أن ينشئها تلقائياً
// لكن يمكنك إنشاؤها يدويّاً:

// 1. Firebase Console > Firestore > Collections
// 2. اضغط على "+" (Create collection)
// 3. اسم Collection: "registry"
// 4. اضغط Create
```

---

## ✅ Final Checklist

قبل الاختبار، تأكد من:

- [ ] Firestore Database موجود وActive
- [ ] Security Rules تسمح بالقراءة والكتابة
- [ ] firebase_options.dart صحيح
- [ ] Firebase.initializeApp() في main.dart
- [ ] Collections موجودة (أو ستُنشأ تلقائياً)
- [ ] Web app registered في Firebase
- [ ] CORS settings صحيح

---

## 🚀 الخطوة التالية:

1. **تحقق من كل البنود أعلاه**
2. **شغّل `flutter run -d chrome`**
3. **ملّء النموذج واضغط Save**
4. **تحقق من Console logs**
5. **تحقق من Firebase Database**

---

**إذا كل شيء ✅، يجب أن تعمل الآن!**

**إذا لسه فيه ❌، أخبرني بالتفاصيل.**
