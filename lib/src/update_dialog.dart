import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'update_gate_result.dart';

Future<void> _openStore(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || url.isEmpty) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // No useful recovery here — the dialog's button stays available to
    // retry, so a launch failure is silently swallowed rather than crashing
    // the update flow.
  }
}

/// A non-dismissible dialog for a forced update: no barrier dismiss, no
/// system back, single "Update Now" action.
Future<void> showForceUpdateDialog(
  BuildContext context,
  UpdateGateResult result,
) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: const Text('Update Required'),
        content: Text(
          result.message.isNotEmpty
              ? result.message
              : 'A required update is available. Please update to continue using the app.',
        ),
        actions: [
          FilledButton(
            onPressed: () => _openStore(result.updateUrl),
            child: const Text('Update Now'),
          ),
        ],
      ),
    ),
  );
}

/// A dismissible dialog for an optional update: "Later" closes it with no
/// persistence — it reappears on the next launch until the app is updated.
Future<void> showOptionalUpdateDialog(
  BuildContext context,
  UpdateGateResult result,
) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Update Available'),
      content: Text(
        result.message.isNotEmpty
            ? result.message
            : 'A new version is available.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Later'),
        ),
        FilledButton(
          onPressed: () async {
            await _openStore(result.updateUrl);
            if (dialogContext.mounted) Navigator.of(dialogContext).pop();
          },
          child: const Text('Update Now'),
        ),
      ],
    ),
  );
}
