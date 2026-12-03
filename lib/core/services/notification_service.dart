import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Kategori bencana untuk simulasi notifikasi peringatan dini.
enum EarlyWarningCategory {
  flood(
    label: 'Banjir',
    subtitle: 'Luapan air & genangan tinggi',
    notificationTitle: 'PERINGATAN DINI! BANJIR TERDETEKSI DI AREA SEKITAR ANDA!',
    notificationBody:
        'Segera amankan barang berharga, matikan aliran listrik bila air naik, dan bersiap evakuasi ke titik aman terdekat.',
    icon: Icons.flood_rounded,
    color: AppColors.primary,
  ),
  earthquake(
    label: 'Gempa Bumi',
    subtitle: 'Guncangan seismik terdeteksi',
    notificationTitle:
        'PERINGATAN DINI! GEMPA BUMI TERDETEKSI DI AREA SEKITAR ANDA!',
    notificationBody:
        'Lindungi kepala, menjauh dari kaca dan bangunan tinggi, lalu keluar menuju area terbuka setelah guncangan mereda.',
    icon: Icons.public_rounded,
    color: AppColors.statusUnverified,
  ),
  landslide(
    label: 'Tanah Longsor',
    subtitle: 'Pergerakan tanah & lereng rawan',
    notificationTitle:
        'PERINGATAN DINI! TANAH LONGSOR TERDETEKSI DI AREA SEKITAR ANDA!',
    notificationBody:
        'Segera menjauh dari lereng curam atau tebing dan ikuti jalur evakuasi menuju posko aman terdekat.',
    icon: Icons.landslide_rounded,
    color: AppColors.tertiary,
  ),
  fire(
    label: 'Kebakaran',
    subtitle: 'Titik api & asap tebal aktif',
    notificationTitle:
        'PERINGATAN DINI! KEBAKARAN TERDETEKSI DI AREA SEKITAR ANDA!',
    notificationBody:
        'Segera tinggalkan area terdampak, hindari menghirup asap tebal, dan hubungi petugas pemadam atau 112.',
    icon: Icons.local_fire_department_rounded,
    color: AppColors.statusVerified,
  );

  const EarlyWarningCategory({
    required this.label,
    required this.subtitle,
    required this.notificationTitle,
    required this.notificationBody,
    required this.icon,
    required this.color,
  });

  final String label;
  final String subtitle;
  final String notificationTitle;
  final String notificationBody;
  final IconData icon;
  final Color color;
}

/// Layanan notifikasi lokal untuk simulasi peringatan dini prioritas tinggi + DND bypass.
class NotificationService {
  static const String _channelId = 'early_warning_alert_v1';
  static const String _channelName = 'Peringatan Dini Bencana';
  static const String _channelDescription =
      'Notifikasi darurat prioritas tinggi untuk simulasi peringatan dini bencana.';
  static const String _soundResourceName = 'warning_alert_5seconds';

  static final Int64List _vibrationPattern =
      Int64List.fromList(<int>[0, 500, 200, 500, 200, 500]);

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final Map<EarlyWarningCategory, ByteArrayAndroidBitmap> _iconCache =
      <EarlyWarningCategory, ByteArrayAndroidBitmap>{};

  bool _initialized = false;
  bool _channelCreated = false;

  /// Inisialisasi plugin notifikasi lokal sekali per sesi.
  Future<void> ensureInitialized() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  /// Memastikan izin Do Not Disturb Policy Access diminta sebelum membuat channel.
  Future<void> _ensureEarlyWarningChannel() async {
    await ensureInitialized();
    if (_channelCreated) return;

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      final hasDndAccess =
          await androidPlugin.hasNotificationPolicyAccess() ?? false;
      if (!hasDndAccess) {
        await androidPlugin.requestNotificationPolicyAccess();
      }

      final channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.max,
        bypassDnd: true,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound(_soundResourceName),
        enableVibration: true,
        vibrationPattern: _vibrationPattern,
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );
      await androidPlugin.createNotificationChannel(channel);
    }

    _channelCreated = true;
  }

  /// Merender ikon kategori bencana menjadi bitmap PNG agar tampil sebagai largeIcon.
  Future<ByteArrayAndroidBitmap?> _getCategoryBitmap(
    EarlyWarningCategory category,
  ) async {
    final cached = _iconCache[category];
    if (cached != null) return cached;

    try {
      const size = 96.0;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));

      final bgPaint = Paint()..color = category.color;
      canvas.drawCircle(
        const Offset(size / 2, size / 2),
        size / 2,
        bgPaint,
      );

      final textPainter = TextPainter(textDirection: TextDirection.ltr)
        ..text = TextSpan(
          text: String.fromCharCode(category.icon.codePoint),
          style: TextStyle(
            fontSize: 52,
            fontFamily: category.icon.fontFamily,
            package: category.icon.fontPackage,
            color: AppColors.onPrimary,
          ),
        )
        ..layout();

      textPainter.paint(
        canvas,
        Offset(
          (size - textPainter.width) / 2,
          (size - textPainter.height) / 2,
        ),
      );

      final picture = recorder.endRecording();
      final image = await picture.toImage(size.toInt(), size.toInt());
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final bitmap = ByteArrayAndroidBitmap(byteData.buffer.asUint8List());
      _iconCache[category] = bitmap;
      return bitmap;
    } catch (_) {
      return null;
    }
  }

  /// Memicu notifikasi lokal simulasi peringatan dini sesuai kategori bencana.
  Future<void> showDisasterEarlyWarning(EarlyWarningCategory category) async {
    await _ensureEarlyWarningChannel();
    final largeIcon = await _getCategoryBitmap(category);

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      channelBypassDnd: true,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound(_soundResourceName),
      enableVibration: true,
      vibrationPattern: _vibrationPattern,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      category: AndroidNotificationCategory.alarm,
      color: category.color,
      largeIcon: largeIcon,
      styleInformation: BigTextStyleInformation(
        category.notificationBody,
        contentTitle: category.notificationTitle,
      ),
    );

    await _plugin.show(
      id: 1001 + category.index,
      title: category.notificationTitle,
      body: category.notificationBody,
      notificationDetails: NotificationDetails(android: androidDetails),
    );
  }
}
