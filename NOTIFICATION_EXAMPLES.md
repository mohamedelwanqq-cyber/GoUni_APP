# أمثلة الاستخدام

## مثال 1: تسجيل طالب جديد

### الخطوات:
1. اضغط على تبويب "تسجيل جديد"
2. أدخل البيانات التالية:
   - الاسم الأول: أحمد
   - الاسم الأخير: محمد
   - رقم الرول: 123
   - رقم الهاتف: 01234567890
   - رقم الهوية: 987654
   - اختر الجامعة: جامعة القاهرة
3. اضغط "حفظ البيانات"

### النتيجة:
```json
// في Firestore - Collection: applications
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "firstName": "أحمد",
  "lastName": "محمد",
  "rollNumber": "123",
  "phoneNumber": "01234567890",
  "studentId": "987654",
  "selectedUniversity": "جامعة القاهرة",
  "timestamp": "2024-05-31T10:30:00Z",
  "status": "pending"
}

// في Firestore - Collection: admin_notifications
{
  "id": "550e8400-e29b-41d4-a716-446655440001",
  "studentName": "أحمد محمد",
  "university": "جامعة القاهرة",
  "rollNumber": "123",
  "timestamp": "2024-05-31T10:30:00Z",
  "read": false,
  "type": "new_application"
}
```

## مثال 2: مراقبة الإشعارات من لوحة الإدارة

### الخطوات:
1. افتح التطبيق في نافذة/جهاز آخر
2. اذهب إلى تبويب "لوحة الإدارة"
3. سترى قائمة الإشعارات الجديدة

### الأحداث:
- 🔊 تشغيل صوت التنبيه تلقائياً
- 💬 ظهور Dialog برسالة الإشعار
- 🔴 تحديد الإشعار كـ "جديد" (بخط أحمر)

## مثال 3: تحديث حالة الإشعار

### الخطوات:
1. في لوحة الإدارة، اضغط على زر "تحديد كمقروء"

### النتيجة:
```json
// تحديث الإشعار
{
  "read": true  // تم تغييره من false
}
```

## مثال 4: تعطيل الصوت

### الخطوات:
1. في لوحة الإدارة، اضغط على أيقونة الصوت (🔊) في الأعلى

### النتيجة:
- تعطيل تشغيل الصوت للإشعارات الجديدة
- ستظهر أيقونة مكتومة (🔇)

## كود الاستدعاء (Code Examples)

### حفظ تطبيق الطالب

```dart
final firestoreService = FirestoreService();

await firestoreService.saveStudentApplication(
  firstName: 'أحمد',
  lastName: 'محمد',
  rollNumber: '123',
  phoneNumber: '01234567890',
  studentId: '987654',
  selectedUniversity: 'جامعة القاهرة',
);
```

### الاستماع للإشعارات في الوقت الفعلي

```dart
final firestoreService = FirestoreService();

firestoreService.getNotificationsStream().listen((notifications) {
  for (var notification in notifications) {
    if (!notification.read) {
      print('إشعار جديد: ${notification.studentName}');
    }
  }
});
```

### تشغيل صوت الإشعار

```dart
final notificationService = NotificationService();

await notificationService.playNotificationSound();
```

### تحديث حالة الإشعار

```dart
final firestoreService = FirestoreService();

await firestoreService.markNotificationAsRead('notification_id');
```

## Firestore Queries

### جلب جميع التطبيقات

```dart
db.collection('applications')
  .orderBy('timestamp', descending: true)
  .snapshots()
```

### جلب الإشعارات الجديدة فقط

```dart
db.collection('admin_notifications')
  .where('read', isEqualTo: false)
  .orderBy('timestamp', descending: true)
  .snapshots()
```

### جلب إشعارات طالب معين

```dart
db.collection('admin_notifications')
  .where('studentName', isEqualTo: 'أحمد محمد')
  .snapshots()
```

## اختبار النظام

### سيناريو الاختبار 1: إشعار واحد

1. افتح النطاق في نافذة واحدة: "نموذج التسجيل"
2. افتح "لوحة الإدارة" في نافذة أخرى
3. سجل طالباً جديداً
4. تحقق من:
   - ✅ البيانات محفوظة في Firestore
   - ✅ الإشعار يظهر في لوحة الإدارة
   - ✅ الصوت يلعب
   - ✅ Dialog يظهر

### سيناريو الاختبار 2: إشعارات متعددة

1. سجل 3 طلاب مختلفين
2. لاحظ:
   - ✅ كل إشعار يلعب صوته
   - ✅ الإشعارات تظهر بترتيب زمني معكوس
   - ✅ يمكن تحديث كل واحد بشكل منفصل

### سيناريو الاختبار 3: الصوت

1. اضغط على أيقونة الصوت لتعطيله
2. سجل طالباً جديداً
3. لاحظ:
   - ✅ لا يلعب صوت
   - ✅ Dialog يظهر بدون صوت

## استكشاف الأخطاء

### المشكلة: الصوت لا يلعب

**الحل:**
1. تأكد من أن `notification.mp3` موجود في `assets/sounds/`
2. تأكد من تحديث `pubspec.yaml` مع `assets: - assets/sounds/`
3. شغّل `flutter clean` و `flutter pub get`
4. أعد تشغيل التطبيق

### المشكلة: الإشعارات لا تظهر

**الحل:**
1. تأكد من تهيئة Firebase بشكل صحيح
2. تحقق من اتصال الإنترنت
3. تحقق من إعدادات أمان Firestore
4. تحقق من أن الـ Collections موجودة

### المشكلة: Dialog لا يظهر

**الحل:**
1. تحقق من أن `_showNotificationDialog()` يُستدعى
2. تأكد من أن `mounted` صحيح
3. أضف `print()` للتصحيح

## نصائح مفيدة

1. **Real-time Updates**: النظام يستمع للتحديثات فوراً من Firestore
2. **Offline**: إذا كان الاتصال معطوباً، سيتم المحاولة مرة أخرى
3. **Notification History**: جميع الإشعارات محفوظة في Firestore
4. **Sound Volume**: يعتمد على إعدادات الجهاز
5. **Test Emails**: يمكنك تسجيل طالب اختبار متعدد مرات

## الملفات الداخلية

### FirestoreService
- `saveStudentApplication()` - حفظ بيانات الطالب
- `getNotificationsStream()` - الاستماع للإشعارات
- `markNotificationAsRead()` - تحديث حالة الإشعار

### NotificationService
- `playNotificationSound()` - تشغيل الصوت
- `stopSound()` - إيقاف الصوت

### UI Components
- `StudentScreen` - نموذج التسجيل
- `AdminScreen` - لوحة الإدارة
- `NotificationCard` - بطاقة الإشعار

---

لمزيد من المساعدة، راجع [NOTIFICATION_SYSTEM_README.md](./NOTIFICATION_SYSTEM_README.md)
