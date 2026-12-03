import 'dart:io';

import 'package:flutter_image_compress_lite/flutter_image_compress_lite.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../theme/theme.dart';

/// Ringkasan status izin perangkat dalam satu sesi aplikasi.
class AppPermissionSnapshot {
  const AppPermissionSnapshot({
    this.locationGranted = false,
    this.cameraGranted = false,
    this.galleryGranted = false,
    this.hasChecked = false,
  });

  final bool locationGranted;
  final bool cameraGranted;
  final bool galleryGranted;
  final bool hasChecked;

  AppPermissionSnapshot copyWith({
    bool? locationGranted,
    bool? cameraGranted,
    bool? galleryGranted,
    bool? hasChecked,
  }) {
    return AppPermissionSnapshot(
      locationGranted: locationGranted ?? this.locationGranted,
      cameraGranted: cameraGranted ?? this.cameraGranted,
      galleryGranted: galleryGranted ?? this.galleryGranted,
      hasChecked: hasChecked ?? this.hasChecked,
    );
  }
}

/// Layanan terpusat untuk memeriksa dan meminta izin lokasi, kamera, dan galeri.
class PermissionService {
  AppPermissionSnapshot _cached = const AppPermissionSnapshot();

  AppPermissionSnapshot get snapshot => _cached;

  /// Memastikan seluruh izin inti diminta sekali per sesi saat masuk beranda.
  ///
  /// Tidak memblokir alur beranda jika pengguna menolak.
  Future<AppPermissionSnapshot> ensureAll({bool forceRefresh = false}) async {
    if (_cached.hasChecked && !forceRefresh) {
      return _cached;
    }

    final locationStatus = await requestLocationPermission();
    final cameraStatus = await requestCameraPermission();
    final galleryStatus = await requestGalleryPermission();

    _cached = AppPermissionSnapshot(
      locationGranted: locationStatus.isGranted,
      cameraGranted: cameraStatus.isGranted,
      galleryGranted: galleryStatus.isGranted || galleryStatus.isLimited,
      hasChecked: true,
    );
    return _cached;
  }

  /// Memeriksa layanan GPS dan meminta izin lokasi saat aplikasi digunakan.
  Future<PermissionStatus> requestLocationPermission() async {
    final serviceEnabled =
        await Permission.locationWhenInUse.serviceStatus.isEnabled;
    if (!serviceEnabled) {
      final current = await Permission.locationWhenInUse.status;
      _cached = _cached.copyWith(locationGranted: current.isGranted);
      return current;
    }

    var status = await Permission.locationWhenInUse.status;
    if (!status.isGranted && !status.isPermanentlyDenied) {
      status = await Permission.locationWhenInUse.request();
    }
    _cached = _cached.copyWith(locationGranted: status.isGranted);
    return status;
  }

  /// Meminta izin kamera untuk pengambilan foto bukti.
  Future<PermissionStatus> requestCameraPermission() async {
    var status = await Permission.camera.status;
    if (!status.isGranted && !status.isPermanentlyDenied) {
      status = await Permission.camera.request();
    }
    _cached = _cached.copyWith(cameraGranted: status.isGranted);
    return status;
  }

  /// Meminta izin galeri (`Permission.photos` untuk Android 13+, fallback `storage`).
  Future<PermissionStatus> requestGalleryPermission() async {
    var status = await Permission.photos.status;
    if (!status.isGranted && !status.isLimited && !status.isPermanentlyDenied) {
      status = await Permission.photos.request();
    }

    if (!status.isGranted && !status.isLimited) {
      var storageStatus = await Permission.storage.status;
      if (!storageStatus.isGranted && !storageStatus.isPermanentlyDenied) {
        storageStatus = await Permission.storage.request();
      }
      if (storageStatus.isGranted) {
        status = storageStatus;
      }
    }

    _cached = _cached.copyWith(
      galleryGranted: status.isGranted || status.isLimited,
    );
    return status;
  }

  /// Meminta izin notifikasi menggunakan `AndroidFlutterLocalNotificationsPlugin.requestNotificationsPermission()`
  /// sesuai dokumentasi resmi plugin (menangani Android 13+ & kompatibel dengan flow DND policy).
  Future<bool> requestNotificationPermission({BuildContext? context}) async {
    final androidPlugin = FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      final granted = await androidPlugin.requestNotificationsPermission();
      if (granted == true) return true;
      final permanentlyDenied = await Permission.notification.isPermanentlyDenied;
      if (context != null && context.mounted && permanentlyDenied) {
        await showPermanentlyDeniedDialog(
          context,
          permissionLabel: 'Notifikasi',
        );
      }
      return granted ?? false;
    }

    final status = await Permission.notification.request();
    return status.isGranted;
  }

  /// Mengambil satu gambar dari kamera/galeri setelah izin diperiksa.
  ///
  /// [context] dipakai untuk snackbar/dialog penjelasan; bila null, penolakan
  /// izin hanya mengembalikan `null` tanpa UI. `isLimited` dianggap diizinkan.
  /// Ukuran maksimal file gambar setelah kompresi: 20 MB.
  static const int maxImageBytes = 20 * 1024 * 1024;

  Future<XFile?> pickImageWithPermission(
    ImageSource source, {
    BuildContext? context,
    int imageQuality = 85,
    ValueChanged<String>? onError,
  }) async {
    final allowed = await _ensureMediaPermission(source, context: context);
    if (!allowed) return null;

    try {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: imageQuality,
      );
      if (file == null) return null;
      return await _compressAndValidate(file, onError: onError);
    } catch (_) {
      // Picker dibatalkan pengguna atau kamera tidak tersedia.
      return null;
    }
  }

  /// Mengambil beberapa gambar dari galeri, mengompresi, dan membuang
  /// gambar yang masih melebihi 20 MB setelah kompresi.
  Future<List<XFile>> pickMultiImagesWithPermission({
    BuildContext? context,
    int imageQuality = 85,
    ValueChanged<String>? onError,
  }) async {
    final allowed = await _ensureMediaPermission(
      ImageSource.gallery,
      context: context,
    );
    if (!allowed) return const <XFile>[];

    try {
      final files = await ImagePicker().pickMultiImage(
        imageQuality: imageQuality,
      );
      final result = <XFile>[];
      for (final file in files) {
        final compressed = await _compressAndValidate(file, onError: onError);
        if (compressed != null) result.add(compressed);
      }
      return result;
    } catch (_) {
      return const <XFile>[];
    }
  }

  /// Kompres file foto, lalu pastikan ukurannya ≤ 20 MB.
  ///
  /// Mengembalikan `null` dan menampilkan snackbar berisi nama file bila
  /// hasil kompresi masih terlalu besar, sehingga file itu tidak ikut dikirim.
  Future<XFile?> _compressAndValidate(
    XFile file, {
    ValueChanged<String>? onError,
  }) async {
    final originalSize = File(file.path).lengthSync();
    final separator = Platform.pathSeparator;
    final lastSeparator = file.path.lastIndexOf(separator);
    final directory = lastSeparator >= 0
        ? file.path.substring(0, lastSeparator)
        : '.';
    final baseName = lastSeparator >= 0
        ? file.path.substring(lastSeparator + 1)
        : file.path;
    final safeName = baseName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final targetPath =
        '$directory${separator}compressed_'
        '${DateTime.now().microsecondsSinceEpoch}_$safeName';

    XFile result = file;
    try {
      final compressed = await FlutterImageCompress.compressAndGetFile(
        file.path,
        targetPath,
        minWidth: 1280,
        minHeight: 720,
        quality: 80,
        format: CompressFormat.jpeg,
      );
      result = XFile(compressed.path, name: file.name, mimeType: 'image/jpeg');
    } catch (_) {
      // Kompresi gagal: pakai file asli bila ukurannya masih aman.
      if (originalSize > maxImageBytes) result = file;
    }

    final resultFile = File(result.path);
    final finalSize = resultFile.existsSync()
        ? resultFile.lengthSync()
        : originalSize;

    if (finalSize > maxImageBytes) {
      onError?.call(
        'Foto ${file.name} terlalu besar '
        '(${(finalSize / 1024 / 1024).toStringAsFixed(1)} MB). '
        'Maksimal 20 MB.',
      );
      return null;
    }
    return result;
  }

  /// Memeriksa izin media dan menampilkan pesan penolakan bila perlu.
  Future<bool> _ensureMediaPermission(
    ImageSource source, {
    BuildContext? context,
  }) async {
    final isCamera = source == ImageSource.camera;
    final label = isCamera ? 'Kamera' : 'Galeri';
    final status = isCamera
        ? await requestCameraPermission()
        : await requestGalleryPermission();

    if (status.isPermanentlyDenied) {
      if (context != null && context.mounted) {
        await showPermanentlyDeniedDialog(context, permissionLabel: label);
      }
      return false;
    }

    if (!status.isGranted && !status.isLimited) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isCamera
                  ? 'Izin kamera diperlukan untuk mengambil foto bukti.'
                  : 'Izin galeri diperlukan untuk memilih foto bukti.',
            ),
          ),
        );
      }
      return false;
    }

    return true;
  }

  /// Menampilkan dialog penjelasan ketika izin ditolak permanen.
  Future<void> showPermanentlyDeniedDialog(
    BuildContext context, {
    required String permissionLabel,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.roundedLg),
        title: Text(
          'Izin $permissionLabel Diperlukan',
          style: AppTypography.headlineSm.copyWith(
            color: AppColors.textHeader,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Pantaura membutuhkan akses $permissionLabel agar fitur pelaporan darurat '
          'dapat berfungsi. Buka Pengaturan Aplikasi untuk mengaktifkannya.',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Nanti'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
            ),
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }
}
