# نظام تسجيل الطلاب والجامعات مع Notifications

## الميزات
✅ نموذج تسجيل طلاب بسيط وسهل  
✅ اختيار الجامعة من قائمة منسدلة  
✅ حفظ البيانات في Firestore  
✅ إشعارات فورية للمسؤول (Admin)  
✅ تشغيل صوت عند وصول إشعار جديد  
✅ Real-time listening بدون إعادة تحميل  
✅ واجهة عربية سهلة الاستخدام  

## الملفات المُنشأة

```
lib/
├── main_new.dart                    # نقطة دخول التطبيق
├── models/
│   └── application_model.dart       # Models للبيانات
├── screens/
│   ├── student_screen.dart          # شاشة تسجيل الطالب
│   └── admin_screen.dart            # لوحة تحكم الإدارة
├── services/
│   ├── firestore_service.dart       # خدمة Firestore
│   └── notification_service.dart    # خدمة الإشعارات والصوت
└── firebase_options.dart            # إعدادات Firebase

assets/
└── sounds/
    └── notification.mp3             # ملف صوت الإشعار
```

## التثبيت والإعداد

### 1. إضافة Dependencies
تم تحديث `pubspec.yaml` بالفعل مع جميع الحزم المطلوبة:
- `firebase_core`
- `cloud_firestore`
- `firebase_messaging`
- `firebase_auth`
- `audioplayers`
- `uuid`
- `flutter_local_notifications`

### 2. تحميل الحزم
```bash
flutter pub get
```

### 3. إضافة ملف الصوت
ضع ملف `notification.mp3` في `assets/sounds/`

يمكنك تحميل ملف صوت من:
- [Notification Sounds](https://www.zapsplat.com/)
- أو استخدام أي ملف mp3 بسيط

### 4. إعداد Firebase
1. اذهب إلى [Firebase Console](https://console.firebase.google.com/)
2. أنشئ مشروع جديد
3. أضف تطبيق Flutter
4. حمل `google-services.json` وضعه في `android/app/`
5. حمل `GoogleService-Info.plist` وضعه في `ios/Runner/`

### 5. إنشاء Firestore Collections

في Firebase Console، أنشئ Collection بهذا الهيكل:

**Collection: applications**
```
{
  "id": "uuid",
  "firstName": "أحمد",
  "lastName": "محمد",
  "rollNumber": "123",
  "phoneNumber": "01234567890",
  "studentId": "987654",
  "selectedUniversity": "جامعة القاهرة",
  "timestamp": Timestamp,
  "status": "pending"
}
```

**Collection: admin_notifications**
```
{
  "studentName": "أحمد محمد",
  "university": "جامعة القاهرة",
  "rollNumber": "123",
  "timestamp": Timestamp,
  "read": false,
  "type": "new_application"
}
```

## تشغيل التطبيق

### خيار 1: استبدال main.dart
```bash
# انسخ محتويات main_new.dart إلى main.dart
# أو غيّر اسم الملف
mv lib/main_new.dart lib/main.dart
```

### خيار 2: تشغيل مباشر
```bash
flutter run -t lib/main_new.dart
```

## طريقة الاستخدام

### شاشة الطالب (Student Screen)
1. اضغط على تبويب "تسجيل جديد"
2. املأ البيانات:
   - الاسم الأول والأخير
   - رقم الرول
   - رقم الهاتف
   - رقم الهوية
   - اختر الجامعة من القائمة
3. اضغط "حفظ البيانات"
4. سيتم حفظ البيانات فوراً في Firestore
5. سيتم إنشاء إشعار للمسؤول تلقائياً

### لوحة تحكم الإدارة (Admin Screen)
1. اضغط على تبويب "لوحة الإدارة"
2. ستظهر الإشعارات الجديدة فوراً
3. عند وصول إشعار جديد:
   - يلعب صوت تنبيه
   - يظهر Dialog بتفاصيل الطلب
4. يمكن تفعيل/تعطيل الصوت من الزر في الأعلى
5. اضغط "تحديد كمقروء" لتحديث حالة الإشعار

## هيكل البيانات

### Student Application
| الحقل | النوع | الوصف |
|------|------|-------|
| id | String | معرّف فريد |
| firstName | String | الاسم الأول |
| lastName | String | الاسم الأخير |
| rollNumber | String | رقم الرول |
| phoneNumber | String | رقم الهاتف |
| studentId | String | رقم الهوية |
| selectedUniversity | String | الجامعة المختارة |
| timestamp | DateTime | وقت التسجيل |
| status | String | حالة الطلب |

### Admin Notification
| الحقل | النوع | الوصف |
|------|------|-------|
| id | String | معرّف فريد |
| studentName | String | اسم الطالب |
| university | String | الجامعة |
| rollNumber | String | رقم الرول |
| timestamp | DateTime | وقت الإشعار |
| read | Boolean | هل تم قراءته |
| type | String | نوع الإشعار |

## المتطلبات الإضافية

### ملف الصوت
تأكد من وضع ملف `notification.mp3` في:
```
assets/sounds/notification.mp3
```

### Firestore Security Rules
في Firebase Console، عيّن هذه القواعد:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;  // للتطوير فقط
    }
  }
}
```

**ملاحظة**: قبل النشر في الإنتاج، عدّل القواعد للأمان الأفضل!

## الأخطاء الشائعة والحلول

### ❌ "خطأ في تحميل الصوت"
- تأكد من وجود `assets/sounds/notification.mp3`
- تأكد من تحديث `pubspec.yaml` مع قسم `assets`

### ❌ "خطأ في الاتصال بـ Firestore"
- تأكد من تهيئة Firebase بشكل صحيح
- تأكد من وجود اتصال إنترنت
- تحقق من إعدادات الأمان في Firestore

### ❌ الإشعارات لا تظهر فوراً
- تحقق من اتصالك بالإنترنت
- أعد تشغيل التطبيق
- تأكد من أن `getNotificationsStream()` يعمل

## تحسينات مستقبلية

- 📧 إضافة إرسال بريد إلكتروني للمسؤول
- 🔔 إشعارات Push عبر Firebase Messaging
- 💾 حفظ مؤقت محلي (Offline Support)
- 📊 لوحة تحليليات
- 🔐 مصادقة أفضل (Admin Auth)
- 📱 تطبيق منفصل للـ Admin

## التواصل والدعم

للمساعدة أو الإبلاغ عن مشاكل، يرجى التواصل معنا.

---

**النسخة**: 1.0.0  
**آخر تحديث**: مايو 2026  
**الحالة**: جاهز للاستخدام
