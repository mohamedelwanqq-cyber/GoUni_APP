# GoUni — Release checklist

## Firebase (بعد تغيير Bundle ID إلى `com.gouni.app`)

1. Firebase Console → أضف تطبيق Android بـ package `com.gouni.app`
2. حمّل `google-services.json` الجديد إلى `android/app/`
3. iOS: Bundle ID `com.gouni.app` + `GoogleService-Info.plist` في `ios/Runner/`
4. نشر القواعد والفهارس:
   ```powershell
   firebase deploy --only firestore:rules,firestore:indexes,storage
   ```

## Android signing (Play Store / Uptodown)

- أنشئ keystore وحدّث `android/app/build.gradle.kts` (release signing)
- حالياً Release يستخدم debug signing — للتجربة فقط

## بناء APK

```powershell
.\scripts\build_apk.ps1
```

## ما تم إصلاحه في الكود

- قواعد Firestore: الطالب لا يغيّر حالة التقديم/المستندات إلا بحقول محددة
- إضافة طالب من الأدمن بدون تسجيل خروج الأدمن
- تبويب أدمن لاعتماد المدفوعات
- إخفاء Visa الوهمية حتى ربط بوابة دفع
- RTL عام، شات بمعالجة أخطاء، إشعارات داخل التطبيق للطالب
- حفظ اللغة والثيم (`shared_preferences`)
- مدونة داخل التطبيق، مسارات الجامعات، بحث من الرئيسية
- تبويب استعجال أدمن، تعديل الباقات من Firestore (`app_packages`)

## قبل الإطلاق (يدوي)

1. `firebase deploy --only firestore:rules,firestore:indexes`
2. `firebase deploy --only functions` (OTP إيميل — مشروع Blaze)
3. توقيع Android: `docs/ANDROID_SIGNING.md`
4. في `auth_config.dart`: `kUseFunctionsEmulator = false` للإنتاج (افتراضي الآن)
5. من حساب super-admin: تبويب **الباقات** → **مزامنة** لرفع الباقات لـ Firestore
