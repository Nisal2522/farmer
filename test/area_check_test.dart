import 'package:cu_farmer/app/core/widgets/area_comparison.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('same size matches', () {
    const c = AreaCheck(mappedHa: 1.83, registeredHa: 1.83);
    expect(c.match, AreaMatch.matches);
    expect(c.diffLabel, 'Same size');
  });

  test('within 5% matches', () {
    const c = AreaCheck(mappedHa: 1.90, registeredHa: 1.83); // +3.8%
    expect(c.match, AreaMatch.matches);
    expect(c.diffLabel, '+0.07 ha · +4%');
  });

  test('5-10% needs a check', () {
    const c = AreaCheck(mappedHa: 1.70, registeredHa: 1.83); // -7.1%
    expect(c.match, AreaMatch.check);
    expect(c.diffLabel, '−0.13 ha · −7%');
  });

  test('over 10% differs', () {
    const c = AreaCheck(mappedHa: 2.20, registeredHa: 1.83); // +20%
    expect(c.match, AreaMatch.differs);
  });

  test('no registered size does not divide by zero', () {
    const c = AreaCheck(mappedHa: 1.0, registeredHa: 0);
    expect(c.pct, 0);
  });
}
