class PlantPin {
  const PlantPin(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// Store only a rounded, neighborhood-scale location, never raw GPS.
  factory PlantPin.approximate(double latitude, double longitude) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw ArgumentError('Invalid plant location.');
    }
    return PlantPin(
      double.parse(latitude.toStringAsFixed(2)),
      double.parse(longitude.toStringAsFixed(2)),
    );
  }

  String get label =>
      '${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)} (approx.)';

  Uri get mapUri => Uri.parse(
      'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude#map=11/$latitude/$longitude');
}
