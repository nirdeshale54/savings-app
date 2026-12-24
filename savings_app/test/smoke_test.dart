import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the phone shows the app as Savings', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:label="Savings"'));
  });
}
