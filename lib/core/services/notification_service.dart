import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import '../models/api_models.dart';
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

/// Layanan notifikasi lokal untuk simulasi peringatan dini & alert area pantauan.
class NotificationService {
  NotificationService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _channelId = 'early_warning_alert_v1';
  static const String _channelName = 'Peringatan Dini Bencana';
  static const String _channelDescription =
      'Notifikasi darurat prioritas tinggi untuk peringatan dini dan area pantauan bencana.';
  static const String _soundResourceName = 'warning_alert_5seconds';
  static const String _seenAlertIdsKey = 'seen_alert_ids';
  static const int _maxStoredAlertIds = 200;

  static final Int64List _vibrationPattern =
      Int64List.fromList(<int>[0, 500, 200, 500, 200, 500]);

  final FlutterSecureStorage _storage;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final Map<EarlyWarningCategory, ByteArrayAndroidBitmap> _iconCache =
      <EarlyWarningCategory, ByteArrayAndroidBitmap>{};

  Set<String>? _seenAlertIds;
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

  /// Memastikan channel peringatan dini dibuat (opsional meminta izin DND).
  Future<void> _ensureEarlyWarningChannel({bool requestDndAccess = false}) async {
    await ensureInitialized();
    if (_channelCreated) return;

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      if (requestDndAccess) {
        try {
          final hasDndAccess =
              await androidPlugin.hasNotificationPolicyAccess() ?? false;
          if (!hasDndAccess) {
            await androidPlugin.requestNotificationPolicyAccess();
          }
        } catch (_) {
          // Jangan blokir pembuatan channel bila intent DND tidak tersedia di perangkat.
        }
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
    await _ensureEarlyWarningChannel(requestDndAccess: true);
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

  /// Menampilkan notifikasi lokal untuk alert area pantauan.
  Future<void> show(
    String title,
    String message, {
    String? alertId,
  }) async {
    await _ensureEarlyWarningChannel();

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final enabled = await androidPlugin.areNotificationsEnabled() ?? true;
      if (!enabled) return;
    }

    final notificationId = alertId != null && alertId.isNotEmpty
        ? 2000 + (alertId.hashCode & 0x7fffffff) % 1000000
        : DateTime.now().millisecondsSinceEpoch & 0x7fffffff;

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
      color: AppColors.primary,
      styleInformation: BigTextStyleInformation(
        message,
        contentTitle: title,
      ),
    );

    await _plugin.show(
      id: notificationId,
      title: title,
      body: message,
      notificationDetails: NotificationDetails(android: androidDetails),
    );
  }

  /// Membandingkan alert dengan ID yang sudah pernah dinotifikasi di secure storage,
  /// lalu memicu notifikasi hanya untuk alert baru dan menyimpan ID-nya.
  Future<void> notifyNewAlerts(List<AlertModel> alerts) async {
    if (alerts.isEmpty) return;

    final seenIds = await _loadSeenAlertIds();
    final newAlerts = <AlertModel>[];

    for (final alert in alerts) {
      if (alert.id.isEmpty || alert.isRead || seenIds.contains(alert.id)) {
        continue;
      }
      seenIds.add(alert.id);
      newAlerts.add(alert);
    }

    if (newAlerts.isEmpty) return;

    await _saveSeenAlertIds(seenIds);
    for (final alert in newAlerts) {
      await show(
        alert.title,
        alert.message,
        alertId: alert.id,
      );
    }
  }

  Future<Set<String>> _loadSeenAlertIds() async {
    final cached = _seenAlertIds;
    if (cached != null) return cached;

    try {
      final raw = await _storage.read(key: _seenAlertIdsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final loaded = decoded.whereType<String>().toSet();
          _seenAlertIds = loaded;
          return loaded;
        }
      }
    } catch (_) {
      // Abaikan data rusak pada storage, mulai ulang cache kosong.
    }

    final empty = <String>{};
    _seenAlertIds = empty;
    return empty;
  }

  Future<void> _saveSeenAlertIds(Set<String> ids) async {
    final list = ids.toList();
    final trimmed = list.length > _maxStoredAlertIds
        ? list.sublist(list.length - _maxStoredAlertIds)
        : list;
    _seenAlertIds = trimmed.toSet();
    await _storage.write(
      key: _seenAlertIdsKey,
      value: jsonEncode(trimmed),
    );
  }

  /// Membersihkan notifikasi aktif & cache saat provider dibuang.
  Future<void> dispose() async {
    await _plugin.cancelAll();
    _iconCache.clear();
  }
}
