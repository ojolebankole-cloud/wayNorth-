import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('web viewport permits desktop, tablet and mobile browser zoom', () {
    final html = File('web/index.html').readAsStringSync();
    expect(html, contains('maximum-scale=5.0'));
    expect(html, contains('user-scalable=yes'));
    expect(html, isNot(contains('user-scalable=no')));
  });
}
