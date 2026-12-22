import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/import_reviews.dart';

Map<String, dynamic> _file() => {
  'format': 'chess-review-button-1',
  'kind': 'live',
  'id': '123',
  'title': 'Ann vs. Bob_1 | Analysis - Chess.com',
  'date': '2026.11.30',
  'labels': ['book', 'greatFind', 'forced', 'skills', 'brilliant'],
};

void main() {
  test('reads a file from the Save review button', () {
    final p = ReviewPage.fromButton(jsonEncode(_file()));
    expect((p.white, p.black, p.kind, p.id), ('Ann', 'Bob_1', 'live', '123'));
    expect(p.month, (2026, 11));
    expect(p.labels, ['book', 'great', 'best', null, 'brilliant']);
  });

  test('the date is optional', () {
    final p = ReviewPage.fromButton(jsonEncode(_file()..['date'] = null));
    expect(p.month, isNull);
  });

  test('refuses other files, missing fields and unknown labels', () {
    for (final bad in [
      <String, dynamic>{'hello': 1},
      _file()..remove('labels'),
      _file()..['title'] = 'Chess.com',
      _file()..['labels'] = ['superb'],
    ]) {
      expect(
        () => ReviewPage.fromButton(jsonEncode(bad)),
        throwsFormatException,
      );
    }
  });
}
