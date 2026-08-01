import 'package:app_update_gate/app_update_gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('evaluateUpdate', () {
    test('current below min supported → forced', () {
      final status = evaluateUpdate(
        currentVersion: '1.0.0',
        minSupportedVersion: '1.2.0',
        latestVersion: '1.5.0',
      );
      expect(status, UpdateStatus.forced);
    });

    test('current between min and latest → optional', () {
      final status = evaluateUpdate(
        currentVersion: '1.3.0',
        minSupportedVersion: '1.2.0',
        latestVersion: '1.5.0',
      );
      expect(status, UpdateStatus.optional);
    });

    test('current equal to latest → none', () {
      final status = evaluateUpdate(
        currentVersion: '1.5.0',
        minSupportedVersion: '1.2.0',
        latestVersion: '1.5.0',
      );
      expect(status, UpdateStatus.none);
    });

    test('current above latest → none', () {
      final status = evaluateUpdate(
        currentVersion: '1.6.0',
        minSupportedVersion: '1.2.0',
        latestVersion: '1.5.0',
      );
      expect(status, UpdateStatus.none);
    });

    test('empty/unconfigured remote values → none', () {
      final status = evaluateUpdate(
        currentVersion: '1.0.0',
        minSupportedVersion: '',
        latestVersion: '',
      );
      expect(status, UpdateStatus.none);
    });

    test('malformed remote values treated as 0.0.0 → none', () {
      final status = evaluateUpdate(
        currentVersion: '1.0.0',
        minSupportedVersion: 'not-a-version',
        latestVersion: 'also-bad',
      );
      expect(status, UpdateStatus.none);
    });

    test('missing patch segment compares as .0 (1.2 == 1.2.0)', () {
      final status = evaluateUpdate(
        currentVersion: '1.2',
        minSupportedVersion: '0.0.0',
        latestVersion: '1.2.0',
      );
      expect(status, UpdateStatus.none);
    });
  });
}
