# 🚀 دليل البدء السريع

## ✅ الخطوات الأساسية (5 دقائق)

### 1️⃣ تثبيت الحزم
```bash
cd c:\gouni_app
flutter pub get
```

### 2️⃣ استبدال main.dart
```bash
# نسخ محتويات main_new.dart إلى main.dart
copy lib\main_new.dart lib\main.dart
```

### 3️⃣ إضافة ملف الصوت
```
ضع ملف notification.mp3 في:
c:\gouni_app\assets\sounds\notification.mp3

(يمكنك استخدام أي ملف mp3 بسيط)
```

### 4️⃣ إعداد Firebase
1. اذهب إلى [Firebase Console](https://console.firebase.google.com)
2. أنشئ مشروع جديد أو استخدم الموجود
3. أضف تطبيق Flutter
4. حمل ملفات التكوين:
   - `google-services.json` → `android/app/`
   - `GoogleService-Info.plist` → `ios/Runner/`

### 5️⃣ شغّل التطبيق
```bash
flutter run
```

---

## 📂 ملخص الملفات المُنشأة

| الملف | الوصف |
|------|-------|
| `lib/main_new.dart` | نقطة دخول التطبيق الجديدة |
| `lib/models/application_model.dart` | Models البيانات |
| `lib/services/firestore_service.dart` | خدمة Firestore |
| `lib/services/notification_service.dart` | خدمة الصوت والإشعارات |
| `lib/screens/student_screen.dart` | شاشة التسجيل |
| `lib/screens/admin_screen.dart` | لوحة الإدارة |
| `assets/sounds/notification.mp3` | ملف الصوت (استبدل الملف النصي) |

---

## 🔧 التكوين الاختياري

### تفعيل الإشعارات المحلية (اختياري)
```dart
// في main.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final localNotifications = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const iosSettings = DarwinInitializationSettings();
  
  await localNotifications.initialize(
    InitializationSettings(android: androidSettings, iOS: iosSettings),
  );
  
  // ... باقي الكود
}
```

### إضافة خدمة الخلفية (اختياري)
```dart
// في pubspec.yaml
workmanager: ^0.5.2

// في main.dart
import 'package:workmanager/workmanager.dart';

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) {
    // استقبال إشعارات في الخلفية
    return Future.value(true);
  });
}

void main() {
  Workmanager().initialize(callbackDispatcher);
  // ...
}
```

---

## 🧪 اختبار سريع

### اختبار 1: التسجيل
```
1. افتح التطبيق
2. اختر "تسجيل جديد"
3. ملء النموذج
4. اضغط "حفظ البيانات"
5. ✅ رسالة نجاح
```

### اختبار 2: الإشعارات
```
1. افتح "لوحة الإدارة" في نافذة أخرى
2. سجل طالب جديد من نافذة أخرى
3. ✅ يجب أن تظهر الإشعارات فوراً
4. ✅ يجب أن يلعب الصوت
5. ✅ يجب أن يظهر Dialog
```

---

## 🐛 استكشاف الأخطاء

### ❌ "Build failed"
```bash
flutter clean
flutter pub get
flutter pub upgrade
flutter run
```

### ❌ "Firebase initialization error"
- تأكد من وضع `google-services.json` و `GoogleService-Info.plist`
- تأكد من أن Firebase Project يدعم Flutter

### ❌ "Sound not playing"
- تأكد من وجود `assets/sounds/notification.mp3`
- تأكد من تحديث `pubspec.yaml` مع قسم assets

### ❌ "Notifications not appearing"
- تأكد من تهيئة Firestore Collections
- تحقق من الاتصال بالإنترنت
- راجع Firebase Console لرؤية الأخطاء

---

## 📊 قاعدة البيانات Firestore

### إنشاء Collections يدويّاً (اختياري)

اضغط على **"Start collection"** في Firebase Console:

**Collection: applications**
```json
{
  "id": "string",
  "firstName": "string",
  "lastName": "string",
  "rollNumber": "string",
  "phoneNumber": "string",
  "studentId": "string",
  "selectedUniversity": "string",
  "timestamp": "timestamp",
  "status": "string"
}
```

**Collection: admin_notifications**
```json
{
  "studentName": "string",
  "university": "string",
  "rollNumber": "string",
  "timestamp": "timestamp",
  "read": "boolean",
  "type": "string"
}
```

---

## 🎯 الخطوات التالية

بعد البدء السريع:

1. ✅ اختبر النظام كاملاً
2. ✅ أضف قواعد أمان Firestore
3. ✅ أضف مصادقة المستخدمين
4. ✅ أضف Push Notifications
5. ✅ أضف تصميم UI متقدم
6. ✅ أضف تقارير وإحصائيات

---

## 📞 الدعم والمساعدة

للمساعدة:
- 📖 اقرأ [NOTIFICATION_SYSTEM_README.md](./NOTIFICATION_SYSTEM_README.md)
- 📝 اقرأ [NOTIFICATION_EXAMPLES.md](./NOTIFICATION_EXAMPLES.md)
- 🔍 تحقق من Flutter Docs: https://flutter.dev
- 🔥 تحقق من Firebase Docs: https://firebase.google.com/docs/flutter/setup

---

**تم الإعداد بنجاح! 🎉**

الآن يمكنك:
- تسجيل الطلاب ✅
- استقبال الإشعارات فوراً ✅
- تشغيل الصوت تلقائياً ✅
- Real-time updates بدون إعادة تحميل ✅

**استمتع باستخدام التطبيق!**
