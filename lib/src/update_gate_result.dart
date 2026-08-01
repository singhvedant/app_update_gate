import 'version_compare.dart';

/// The outcome of [VersionGateService.check] — what the caller should show,
/// with the copy and store URL to show it with.
class UpdateGateResult {
  final UpdateStatus status;
  final String message;
  final String updateUrl;

  const UpdateGateResult({
    required this.status,
    required this.message,
    required this.updateUrl,
  });

  static const none = UpdateGateResult(
    status: UpdateStatus.none,
    message: '',
    updateUrl: '',
  );
}
