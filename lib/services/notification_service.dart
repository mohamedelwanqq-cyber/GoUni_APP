import 'package:audioplayers/audioplayers.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  
  late AudioPlayer _audioPlayer;
  
  factory NotificationService() {
    return _instance;
  }
  
  NotificationService._internal() {
    _audioPlayer = AudioPlayer();
  }
  
  Future<void> playNotificationSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      print('خطأ في تشغيل الصوت: $e');
    }
  }
  
  Future<void> stopSound() async {
    await _audioPlayer.stop();
  }
  
  void dispose() {
    _audioPlayer.dispose();
  }
}
