import 'dart:ui';

import 'package:bloxie/core/theme/breakpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Breakpoints.classify', () {
    test('small and regular phones are compact', () {
      expect(Breakpoints.classify(const Size(320, 568)), ScreenClass.compact);
      expect(Breakpoints.classify(const Size(390, 844)), ScreenClass.compact);
    });

    test('landscape phones stay compact', () {
      expect(Breakpoints.classify(const Size(844, 390)), ScreenClass.compact);
    });

    test('tablets are medium', () {
      expect(Breakpoints.classify(const Size(768, 1024)), ScreenClass.medium);
    });

    test('desktop windows are expanded', () {
      expect(Breakpoints.classify(const Size(1280, 800)), ScreenClass.expanded);
    });
  });

  test('text scale range is sane', () {
    expect(Breakpoints.minTextScale, lessThan(1));
    expect(Breakpoints.maxTextScale, greaterThan(1));
  });

  test('wide, compact-height and compact-width predicates', () {
    expect(Breakpoints.isWide(const Size(844, 390)), isTrue);
    expect(Breakpoints.isWide(const Size(390, 844)), isFalse);
    expect(Breakpoints.isWide(Size.zero), isFalse);
    expect(Breakpoints.isCompactHeight(const Size(800, 340)), isTrue);
    expect(Breakpoints.isCompactHeight(const Size(390, 844)), isFalse);
    expect(Breakpoints.isCompactWidth(const Size(320, 568)), isTrue);
    expect(Breakpoints.isCompactWidth(const Size(390, 844)), isFalse);
  });
}
