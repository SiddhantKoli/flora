import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/plant_pin.dart';

class PlantPinException implements Exception {
  const PlantPinException(this.message);
  final String message;
  @override
  String toString() => message;
}

class PlantPinService {
  const PlantPinService();

  Future<PlantPin> captureApproximatePin() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const PlantPinException(
          'Turn on Location in your phone settings, then try again.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const PlantPinException(
          'Location was not allowed. You can continue without a pin.');
    }
    try {
      final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 15)));
      return PlantPin.approximate(position.latitude, position.longitude);
    } on TimeoutException {
      throw const PlantPinException(
          'Could not get a location yet. Try outside or save without a pin.');
    } catch (_) {
      throw const PlantPinException(
          'Could not get a location. You can continue without a pin.');
    }
  }

  Future<void> openMap(PlantPin pin) async {
    try {
      if (await launchUrl(pin.mapUri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // The map app may be missing or unable to handle the link.
    }
    throw const PlantPinException('Could not open a map on this phone.');
  }
}
