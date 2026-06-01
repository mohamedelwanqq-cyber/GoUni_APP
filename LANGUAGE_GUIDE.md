# 🌍 دليل إدارة اللغات في GoUni

## 📋 نظرة عامة

التطبيق يدعم **العربية والإنجليزية** بالكامل. نظام إدارة اللغات يضمن أن جميع النصوص في الواجهة مترجمة بشكل متسق عند التبديل بين اللغات.

## 🏗️ المكونات الرئيسية

### 1. **AppNotifier** (`core/l10n/app_locale.dart`)
متغير عام `app` يدير حالة اللغة الحالية:
```dart
import '../../core/l10n/app_locale.dart';

// التحقق من اللغة الحالية
if (app.isArabic) { /* نص عربي */ }

// التبديل بين اللغات
app.toggleLang(); // يحفظ التفضيل تلقائياً
```

### 2. **AppStrings** (`core/l10n/app_strings.dart`)
مستودع مركزي لجميع النصوص الثابتة مع الترجمة الكاملة:
```dart
import '../../core/l10n/app_strings.dart';

Text(AppStrings.save) // يتغير تلقائياً حسب اللغة
```

### 3. **L10n** (`core/l10n/localized_field.dart`)
لاستخراج الحقول الثنائية اللغة من Firestore (`nameAr`/`nameEn`):
```dart
String name = L10n.universityName(data);
```

## ✅ قائمة التحقق للمطورين

عند إضافة نص جديد في التطبيق:

### ✨ **الطريقة الصحيحة:**
```dart
// 1️⃣ أضف النص إلى AppStrings
static String get myNewString => 
    app.t('النص العربي', 'English text');

// 2️⃣ استخدمه في الواجهة
Text(AppStrings.myNewString)
```

### ❌ **لا تفعل:**
```dart
// ❌ نص مباشر (HARDCODED)
Text('Pay now') // سيبقى إنجليزي دائماً

// ❌ نص مباشر مع app.t()
Text(app.t('ادفع', 'Pay now')) // قد يُنسى عند الصيانة

// ❌ نصوص مختلطة
Text(app.isArabic ? 'ادفع' : 'Pay now') // معقد وصعب الصيانة
```

## 📝 أمثلة الاستخدام

### مثال 1: إضافة نص بسيط
```dart
// في app_strings.dart
static String get payNow => app.t('ادفع الآن', 'Pay now');

// في الشاشة
ElevatedButton(
  child: Text(AppStrings.payNow),
)
```

### مثال 2: نصوص بمتغيرات
```dart
static String paymentAmount(int amount) => 
    app.t('المبلغ: $amount ج.م', 'Amount: $amount EGP');

Text(AppStrings.paymentAmount(250))
```

### مثال 3: استخراج من Firestore
```dart
// البيانات من Firestore
{
  'nameAr': 'القاهرة',
  'nameEn': 'Cairo'
}

// الاستخراج
String cityName = L10n.universityCity(data);
// ترجع 'القاهرة' للعربية، 'Cairo' للإنجليزية
```

## 🔄 عند تغيير اللغة

عندما ينقر المستخدم على زر تبديل اللغة:
```dart
ElevatedButton(
  onPressed: () {
    app.toggleLang(); // يحفظ التفضيل تلقائياً
    // يُعيد بناء الواجهة تلقائياً
  },
  child: Text(app.isArabic ? 'English' : 'العربية'),
)
```

## 🎯 الحقول الثنائية اللغة في Firestore

تأكد من أن جميع البيانات من Firestore تحتوي على حقول منفصلة:

### ✅ الصيغة الصحيحة:
```json
{
  "nameAr": "جامعة القاهرة",
  "nameEn": "Cairo University",
  "descriptionAr": "...",
  "descriptionEn": "..."
}
```

### ❌ الصيغة الخاطئة:
```json
{
  "name": "Cairo University" // ❌ لغة واحدة فقط
}
```

## 📱 عدم نسيان اللغات

عند إضافة ميزة جديدة تتضمن نصوص:
1. **أضف النصوص الكاملة** في `AppStrings`
2. **استخدم `AppStrings.xxx`** في جميع الملفات
3. **تجنب `app.t()` المباشر** في الملفات (احفظه في `AppStrings` فقط)

## 🐛 استكشاف الأخطاء

### النص يبقى في لغة واحدة:
```dart
// ❌ السبب: نص مباشر
Text('Hello') 

// ✅ الحل
Text(AppStrings.hello)
```

### اللغة لا تتغير عند التبديل:
```dart
// ❌ السبب: استخدام متغير عادي
final greeting = 'Hello'; // سُحب مرة واحدة

// ✅ الحل: استخدم AppStrings (يُحدّث مع كل تغيير)
Text(AppStrings.hello)
```

## 📚 الملفات الرئيسية
- `lib/core/l10n/app_locale.dart` - إدارة حالة اللغة
- `lib/core/l10n/app_strings.dart` - **مستودع النصوص الرئيسي**
- `lib/core/l10n/localized_field.dart` - استخراج البيانات الثنائية اللغة

---

**نصيحة:** كلما أضفت نصاً جديداً، أضفه إلى `AppStrings` فوراً! هذا يضمن عدم نسيان الترجمة لاحقاً.
