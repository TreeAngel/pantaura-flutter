import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/providers.dart';
import '../home/home_notifier.dart';
import '../incidents/add_report/add_report_state.dart';
import '../map/map_notifier.dart';
import 'create_report_state.dart';

/// Notifier form laporan bencana baru.
class CreateReportNotifier extends AsyncNotifier<CreateReportData> {
  @override
  Future<CreateReportData> build() async => CreateReportData.initial();

  Future<void> refreshLocation() async {
    final current = state.value;
    if (current == null || current.isLocating) return;

    state = AsyncData(current.copyWith(isLocating: true));
    try {
      final status = await ref
          .read(permissionServiceProvider)
          .requestLocationPermission();
      if (!status.isGranted) {
        state = AsyncData(current.copyWith(isLocating: false));
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      state = AsyncData(
        current.copyWith(
          pin: LatLng(position.latitude, position.longitude),
          isLocating: false,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(isLocating: false));
    }
  }

  /// [point] null berarti pin dihapus pengguna (tap pin kedua kali).
  void movePin(LatLng? point) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        pin: point,
        clearPin: point == null,
      ),
    );
  }

  void setDisasterType(String type) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(disasterType: type));
  }

  void setAddress(String address) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(address: address));
  }

  Future<void> capturePhoto(
    BuildContext context,
    ValueChanged<String> onError,
  ) =>
      _pickMedia(ImageSource.camera, context, onError);

  Future<void> pickGallery(
    BuildContext context,
    ValueChanged<String> onError,
  ) =>
      _pickMedia(ImageSource.gallery, context, onError);

  Future<void> _pickMedia(
    ImageSource source,
    BuildContext context,
    ValueChanged<String> onError,
  ) async {
    final current = state.value;
    if (current == null || current.mediaFiles.length >= kMaxReportMediaCount) {
      return;
    }
    final file = await ref
        .read(permissionServiceProvider)
        .pickImageWithPermission(source, context: context, onError: onError);
    if (file == null || !context.mounted) return;
    final latest = state.value;
    if (latest == null || latest.mediaFiles.length >= kMaxReportMediaCount) {
      return;
    }
    state = AsyncData(
      latest.copyWith(mediaFiles: [...latest.mediaFiles, file]),
    );
  }

  void removeMedia(int index) {
    final current = state.value;
    if (current == null || index < 0 || index >= current.mediaFiles.length) {
      return;
    }
    final updated = List<XFile>.from(current.mediaFiles)..removeAt(index);
    state = AsyncData(current.copyWith(mediaFiles: updated));
  }

  void setDescription(String description) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(description: description));
  }

  /// Menambahkan atau menghapus teks cepat dari deskripsi.
  String? toggleQuickText(String text) {
    final current = state.value;
    if (current == null) return null;
    final next = toggleQuickTextInDescription(current.description, text);
    if (next == current.description) return next;
    state = AsyncData(current.copyWith(description: next));
    return next;
  }

  /// Kirim laporan; sukses → invalidate provider lalu caller melakukan pop.
  Future<bool> submit() async {
    final current = state.value;
    final pin = current?.pin;
    if (current == null || current.isSubmitting) return false;

    if (pin == null) {
      state = AsyncData(
        current.copyWith(errorMessage: 'Tentukan titik lokasi kejadian.'),
      );
      return false;
    }
    if (current.mediaFiles.isEmpty) {
      state = AsyncData(
        current.copyWith(errorMessage: 'Lampirkan minimal 1 foto bukti.'),
      );
      return false;
    }
    final cleanDescription = current.description.trim();
    if (cleanDescription.length < kMinReportDescriptionLength) {
      state = AsyncData(
        current.copyWith(
          errorMessage:
              'Deskripsi minimal $kMinReportDescriptionLength karakter.',
        ),
      );
      return false;
    }

    state = AsyncData(
      current.copyWith(isSubmitting: true, clearErrorMessage: true),
    );
    try {
      final files = <MultipartFile>[];
      for (final file in current.mediaFiles) {
        files.add(await MultipartFile.fromFile(file.path));
      }
      final createdReport = await ref
          .read(reportServiceProvider)
          .createReport(
            disasterType: current.disasterType,
            latitude: pin.latitude,
            longitude: pin.longitude,
            description: cleanDescription,
            address: current.address.trim().isEmpty
                ? null
                : current.address.trim(),
            mediaFiles: files,
          );
      final targetIncidentId = createdReport.incidentId.isNotEmpty
          ? createdReport.incidentId
          : (createdReport.incident?.id ?? '');
      if (targetIncidentId.isNotEmpty) {
        try {
          await ref
              .read(incidentServiceProvider)
              .toggleConfirm(targetIncidentId);
        } catch (_) {
          // Jangan gagalkan alur pembuatan laporan jika konfirmasi otomatis gagal.
        }
      }
      ref.invalidate(homeNotifierProvider);
      ref.invalidate(mapProvider);
      state = AsyncData(current.copyWith(isSubmitting: false));
      return true;
    } catch (_) {
      state = AsyncData(
        current.copyWith(
          isSubmitting: false,
          errorMessage: 'Gagal mengirim laporan. Periksa koneksi internet Anda.',
        ),
      );
      return false;
    }
  }

  /// Kembalikan form ke kondisi awal sebelum screen ditutup.
  void reset() => state = AsyncData(CreateReportData.initial());
}

/// autoDispose: state form dibuang saat screen tidak lagi didengarkan.
final createReportProvider =
    AsyncNotifierProvider.autoDispose<CreateReportNotifier, CreateReportData>(
      CreateReportNotifier.new,
    );
