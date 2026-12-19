import 'package:chess_review/ui/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('time controls', () {
    expect(formatTimeControl('180'), '3 min');
    expect(formatTimeControl('180+2'), '3+2');
    expect(formatTimeControl('600+5'), '10+5');
    expect(formatTimeControl('30'), '30 s');
    expect(formatTimeControl('1/86400'), '1 day');
    expect(formatTimeControl('1/259200'), '3 days');
  });
}
