import 'package:flutter_test/flutter_test.dart';
import 'package:flora/data/plant_pin.dart';

void main() {
  test('rounds coordinates before they can be stored or shared with a map', () {
    final pin = PlantPin.approximate(18.520123, 73.856789);
    expect(pin.latitude, 18.52);
    expect(pin.longitude, 73.86);
    expect(pin.mapUri.toString(), contains('18.52'));
    expect(pin.mapUri.toString(), isNot(contains('18.520123')));
  });

  test('rejects invalid coordinates', () {
    expect(() => PlantPin.approximate(91, 0), throwsArgumentError);
  });
}
