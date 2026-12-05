import 'package:flutter_test/flutter_test.dart';
import 'package:ai_career_mate/services/email_check.dart';

void main() {
  test('accepts normal emails', () {
    expect(checkEmail('areeba@gmail.com'), isNull);
    expect(checkEmail('tester1@example.com'), isNull);
    expect(checkEmail('student@university.edu.pk'), isNull);
  });

  test('rejects a bad format', () {
    expect(checkEmail(''), isNotNull);
    expect(checkEmail('areeba@gmail'), isNotNull);
  });

  test('rejects typos of popular domains', () {
    expect(checkEmail('areeba@gmal.com'), isNotNull);
    expect(checkEmail('areeba@gmail.con'), isNotNull);
    expect(checkEmail('areeba@ml.com'), isNotNull);
  });
}