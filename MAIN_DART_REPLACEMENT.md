# 🔄 خطوات استبدال main.dart

## ⚠️ تحذير مهم
يجب أن تحتفظ بالإعدادات والتكاملات الموجودة في main.dart الحالي!

---

## الخيار 1️⃣: الاستبدال البسيط (الموصى به)

### للمستخدمين الذين ليس لديهم تعديلات مخصصة على main.dart

```bash
# الطريقة 1: استخدام أمر الـ copy
copy lib\main_new.dart lib\main.dart

# الطريقة 2: نسخ يدوي
# 1. افتح lib/main_new.dart
# 2. انسخ كل المحتوى
# 3. افتح lib/main.dart
# 4. احذف المحتوى الحالي
# 5. الصق المحتوى الجديد
# 6. احفظ الملف
```

---

## الخيار 2️⃣: الدمج الآمن (الموصى به للمشاريع المعقدة)

### إذا كان لديك تعديلات مخصصة على main.dart

```dart
// في lib/main.dart الموجود، أضف الصفوف الجديدة:

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/student_screen.dart';      // ✅ أضف هذا
import 'screens/admin_screen.dart';        // ✅ أضف هذا

// احتفظ بـ Firebase initialization الموجود

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const GoUniApp());  // غيّر من التطبيق الحالي إلى GoUniApp
}

// ثم أضف باقي الكود من main_new.dart
// (GoUniApp, HomePage, وجميع الـ widgets)
```

---

## الخيار 3️⃣: التشغيل بدون استبدال

إذا لم تريد استبدال main.dart:

```bash
# شغّل التطبيق مع تحديد main_new.dart
flutter run -t lib/main_new.dart
```

---

## 📋 Checklist قبل الاستبدال

- [ ] عمل نسخة احتياطية من main.dart الحالي
- [ ] التأكد من عدم وجود تعديلات مخصصة مهمة في main.dart
- [ ] التأكد من تثبيت جميع dependencies (`flutter pub get`)
- [ ] التأكد من وجود firebase_options.dart

---

## ✅ بعد الاستبدال

```bash
# 1. نظّف build cache
flutter clean

# 2. أعد تثبيت dependencies
flutter pub get

# 3. شغّل التطبيق
flutter run

# أو شغّل مع platform محدد
flutter run -d windows
flutter run -d chrome
flutter run -d emulator-5554
```

---

## 🔧 إذا حدثت مشاكل

### ❌ خطأ: "firebase_options.dart not found"
```
✅ الحل: تأكد من وجود firebase_options.dart في lib/
        إذا لم يكن موجوداً، أعِده من خلال:
        flutterfire configure
```

### ❌ خطأ: "StudentScreen not found"
```
✅ الحل: تأكد من إنشاء lib/screens/student_screen.dart
        تم إنشاؤه بالفعل، لكن تحقق من المسار
```

### ❌ خطأ: "Cannot find symbol 'GoUniApp'"
```
✅ الحل: استخدم lib/main_new.dart بشكل مباشر:
        flutter run -t lib/main_new.dart
```

---

## 📝 مقارنة بين الخيارات

| الخيار | الميزات | العيوب |
|-------|--------|-------|
| 1: الاستبدال البسيط | سريع، مباشر | قد تفقد تعديلات |
| 2: الدمج الآمن | آمن، محافظ | قد يكون معقد |
| 3: التشغيل بدون استبدال | آمن جداً | يجب تحديد الـ target دائماً |

---

## 🎯 التوصية

### للمستخدمين العاديين:
```bash
copy lib\main_new.dart lib\main.dart
flutter clean
flutter pub get
flutter run
```

### للمستخدمين المتقدمين:
```
استخدم الخيار 2 (الدمج الآمن)
للحفاظ على التعديلات المخصصة
```

### للاختبار السريع:
```bash
flutter run -t lib/main_new.dart
```

---

## 📚 ملفات مرتبطة

- `lib/main_new.dart` - الملف الجديد
- `lib/screens/student_screen.dart` - شاشة التسجيل
- `lib/screens/admin_screen.dart` - لوحة الإدارة
- `QUICK_START.md` - البدء السريع

---

**اختر الخيار الأنسب لك وابدأ الآن!** 🚀
