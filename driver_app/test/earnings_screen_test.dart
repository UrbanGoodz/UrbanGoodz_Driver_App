import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The earnings page once drew a chart from fixed numbers, whatever the driver had earned.
void main() {
  test('earnings page only shows figures from the account', () {
    final source = File('lib/screens/earnings_screen.dart').readAsStringSync();
    expect(source, isNot(contains('heights = [')));
    expect(source, contains('controller.todayEarnings.value'));
    expect(source, contains('controller.recentPayouts'));
  });
}
