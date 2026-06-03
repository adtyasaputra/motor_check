// lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);
    _initialized = true;
  }

  static Future<void> kirimNotifikasiPerluGanti(
      List<String> namaPartList) async {
    if (namaPartList.isEmpty) return;

    final isi = namaPartList.length == 1
        ? '${namaPartList[0]} sudah waktunya diganti!'
        : '${namaPartList.length} part perlu diganti: ${namaPartList.join(', ')}';

    const androidDetails = AndroidNotificationDetails(
      'servis_motor',
      'Servis Motor',
      channelDescription: 'Notifikasi pengingat servis motor',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      0,
      '🏍️ Waktunya Servis Motor!',
      isi,
      details,
    );
  }

  static Future<void> cekDanKirimNotifikasi({
    required List<String> partPerluGanti,
  }) async {
    await init();
    if (partPerluGanti.isNotEmpty) {
      await kirimNotifikasiPerluGanti(partPerluGanti);
    }
  }
}
