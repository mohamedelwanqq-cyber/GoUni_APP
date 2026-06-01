# 🚀 Quick Test - University Image Upload

## الخطوات:

### 1. تشغيل التطبيق
```bash
cd c:\gouni_app
flutter run
```

### 2. تسجيل الدخول كـ Admin
- البريد الإلكتروني: admin@example.com (أو أي admin account)
- اضغط "Continue"

### 3. الذهاب إلى Admin Dashboard
- اختر "Universities"
- أو الـ Sidebar

### 4. إضافة جامعة جديدة
- اضغط "Add University" أو "+"
- أدخل البيانات:
  - اسم الجامعة
  - المدينة
  - وصف

### 5. إضافة صور (الاختبار الأساسي)
- اضغط "Select Logo" → اختر صورة (صغيرة < 2 MB)
- اضغط "Select Cover" → اختر صورة
- اضغط "Add Gallery Image" → اختر صور متعددة

### 6. حفظ الجامعة
- اضغط "Save" أو "Add University"
- **المتوقع:**
  - ✅ الشاشة تُغلق فوراً
  - ✅ رسالة خضراء: "تم حفظ الجامعة"
  - ⏳ بعد 2-5 ثوانٍ: رسالة "صور الجامعة تم رفعها"

### 7. التحقق من نجاح الصور
- روح على Firebase Console → Storage
- يجب أن تكون الصور في: `universities/{uniId}/`

---

## Debug Logs (إذا أردت مشاهدة التفاصيل)
في Terminal ابحث عن:
```
📤 Firebase Storage: Uploading to universities/...
✅ Firebase Storage: File uploaded successfully: https://...
✅ Background image upload completed successfully
```

---

## ⚠️ في حالة المشاكل

### المشكلة: "Permission denied"
- **السبب:** أنت لست admin
- **الحل:** استخدم admin account

### المشكلة: صور لم تُرفع بعد دقيقة
- **التحقق:** انظر في Terminal لوجود أخطاء
- **السبب المحتمل:** صور كبيرة > 8 MB
- **الحل:** جرّب صور أصغر

### المشكلة: "Network error"
- **السبب:** مشكلة في الـ Firebase connection
- **الحل:** تحقق من الـ internet connection

---

## ملاحظات الأداء
- الجامعة تُحفظ في Firestore: ~1-2 ثانية
- الصور تُرفع في الخلفية: 5-30 ثانية (حسب الحجم)
- المستخدم لا ينتظر الصور - تُرفع بدون blocking

---

## Success Indicators ✅
✅ "تم حفظ الجامعة" يظهر فوراً  
✅ الشاشة تُغلق فوراً  
✅ في Dashboard، الجامعة الجديدة معروضة  
✅ بعد دقيقة: رسالة "صور الجامعة تم رفعها"  
✅ في Firebase Storage: الصور مُحفوظة بنجاح
