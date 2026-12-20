import 'package:chess_review/ui/widgets/fade_rise.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ISO codes become flag emoji', () {
    expect(CountryFlag.emoji('US'), '\u{1F1FA}\u{1F1F8}');
    expect(CountryFlag.emoji('bg'), '\u{1F1E7}\u{1F1EC}');
  });

  test("chess.com's UK nations get their own flags", () {
    expect(CountryFlag.emoji('XE'), startsWith('\u{1F3F4}'));
    expect(CountryFlag.emoji('XS'), isNotNull);
  });

  test('other X- codes and junk show no flag', () {
    expect(CountryFlag.emoji('XX'), isNull); // international
    expect(CountryFlag.emoji('XA'), isNull);
    expect(CountryFlag.emoji('USA'), isNull);
  });
}
