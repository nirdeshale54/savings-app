import 'package:app/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rupees use Indian grouping', () {
    expect(rupees(0), 'Rs 0');
    expect(rupees(500), 'Rs 500');
    expect(rupees(12000), 'Rs 12,000');
    expect(rupees(100000), 'Rs 1,00,000');
    expect(rupees(12345678), 'Rs 1,23,45,678');
  });
}
