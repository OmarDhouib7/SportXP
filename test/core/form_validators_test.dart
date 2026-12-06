import 'package:flutter_test/flutter_test.dart';
import 'package:sport_xp/core/validation/form_validators.dart';

void main() {
  group('FormValidators', () {
    test('validates names cleanly', () {
      expect(FormValidators.name('', fieldLabel: 'Le prénom'), isNotNull);
      expect(FormValidators.name('A', fieldLabel: 'Le prénom'), isNotNull);
      expect(FormValidators.name('  Alex  ', fieldLabel: 'Le prénom'), isNull);
    });

    test('validates emails', () {
      expect(FormValidators.email(''), isNotNull);
      expect(FormValidators.email('invalid-email'), isNotNull);
      expect(FormValidators.email('alex@sportxp.app'), isNull);
    });

    test('validates new passwords and confirmation', () {
      expect(FormValidators.newPassword(''), isNotNull);
      expect(FormValidators.newPassword('short1'), isNotNull);
      expect(FormValidators.newPassword('onlyletters'), isNotNull);
      expect(FormValidators.newPassword('12345678'), isNotNull);
      expect(FormValidators.newPassword('Sportxp1'), isNull);

      expect(FormValidators.confirmPassword('', 'Sportxp1'), isNotNull);
      expect(FormValidators.confirmPassword('Other123', 'Sportxp1'), isNotNull);
      expect(FormValidators.confirmPassword('Sportxp1', 'Sportxp1'), isNull);
    });

    test('validates optional image URLs and presets', () {
      expect(FormValidators.optionalImageUrl(''), isNull);
      expect(FormValidators.optionalImageUrl('preset:runner'), isNull);
      expect(
        FormValidators.optionalImageUrl('https://cdn.sportxp.app/a.png'),
        isNull,
      );
      expect(FormValidators.optionalImageUrl('ftp://bad.url'), isNotNull);
    });
  });
}
