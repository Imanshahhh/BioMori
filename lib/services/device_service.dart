
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class DeviceService {
  DeviceService._();
  static final DeviceService instance = DeviceService._();

  final ImagePicker _picker = ImagePicker();

  /// Set when getCurrentLocation() returns null, with a message for the user.
  String? lastLocationError;

  /// Returns the saved photo path, or null if the user cancelled.
  Future<String?> pickPhoto({required bool fromCamera}) async {
    final XFile? picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );

    if (picked == null) return null;

    // Copy into the app's own folder so the photo isn't lost
    // when the picker's temporary file is cleaned up.
    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(dir.path, 'photos'));

    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }

    final dest = p.join(
      photosDir.path,
      '${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}',
    );

    await File(picked.path).copy(dest);
    return dest;
  }

  /// Returns the current position, or null if unavailable.
  Future<Position?> getCurrentLocation() async {
    lastLocationError = null;

    if (!await Geolocator.isLocationServiceEnabled()) {
      lastLocationError =
          'GPS is off. Turn on location to add a place.';
      return null;
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      lastLocationError =
          'Location permission denied. You can still save without a place.';
      return null;
    }

    if (permission == LocationPermission.deniedForever) {
      lastLocationError =
          'Location is blocked. Turn it on in Settings > Apps > BioMori > Permissions.';
      return null;
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      lastLocationError =
          'Could not get your location. Tap refresh to try again.';
      return null;
    }
  }
}
