/// إعداد Cloudinary لرفع الصور (مجاني ضمن حدود الحساب).
///
/// 1) من [Cloudinary Console](https://console.cloudinary.com):
///    - **Cloud name** من الصفحة الرئيسية (مثلاً اسم الحساب).
/// 2) **Settings → Upload → Upload presets → Add upload preset**
///    - Signing mode: **Unsigned**
///    - الاسم مثلاً: `gouni_unsigned`
/// 3) ضع القيم في environment variables:
///    - `CLOUDINARY_CLOUD_NAME`
///    - `CLOUDINARY_UPLOAD_PRESET`
///
/// لا تضع **API Secret** داخل التطبيق — يكفي Cloud name + Upload preset غير موقّع.
///
/// **أمان:** في Cloudinary قيّد الـ preset بمجلد `gouni/`، حجم أقصى، وأنواع MIME (صور/PDF فقط).
///
/// **لتشغيل التطبيق مع environment variables:**
/// ```bash
/// flutter run --dart-define=CLOUDINARY_CLOUD_NAME=your_cloud_name --dart-define=CLOUDINARY_UPLOAD_PRESET=your_preset
/// ```
class CloudinaryConfig {
  CloudinaryConfig._();

  static const String _envCloudName = String.fromEnvironment('CLOUDINARY_CLOUD_NAME', defaultValue: 'drawcktys');
  static const String _envUploadPreset = String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET', defaultValue: 'gouni_unsigned');

  static String get cloudName => _envCloudName;

  static String get uploadPreset => _envUploadPreset;

  static bool get isConfigured =>
      cloudName.isNotEmpty && uploadPreset.isNotEmpty;

  /// Throws exception if not configured
  static void validate() {
    if (!isConfigured) {
      throw Exception(
        'Cloudinary not configured. Please set CLOUDINARY_CLOUD_NAME and CLOUDINARY_UPLOAD_PRESET environment variables.\n'
        'Example: flutter run --dart-define=CLOUDINARY_CLOUD_NAME=your_cloud_name --dart-define=CLOUDINARY_UPLOAD_PRESET=your_preset',
      );
    }
  }
}
