import 'dart:io';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'update_gate_result.dart';
import 'version_compare.dart';

/// Reports a warning from within [VersionGateService.check]. Defaults to
/// [debugPrint]; pass your app's logger to route these through it instead.
typedef UpdateGateLogger = void Function(String message, {Object? error});

void _defaultLogger(String message, {Object? error}) {
  debugPrint(error == null ? message : '$message: $error');
}

const List<String> _keySuffixes = [
  'min_supported_version',
  'latest_version',
  'update_message',
  'update_url',
];

/// Fetches Firebase Remote Config and evaluates whether the running app
/// needs a forced or optional update.
class VersionGateService {
  VersionGateService._();

  /// Fetches Remote Config and evaluates whether [appPrefix] on this
  /// platform needs an update. [appPrefix] identifies the consuming app
  /// (e.g. `"frontend"`, `"dashboard"`) and combines with the platform
  /// (`"ios"`/`"android"`) to read keys named
  /// `{appPrefix}_{platform}_{min_supported_version|latest_version|update_message|update_url}`.
  ///
  /// Always fails open ([UpdateGateResult.none]) on web, unsupported
  /// platforms, or any fetch/lookup error — this must never block app
  /// startup on a network error.
  static Future<UpdateGateResult> check({
    required String appPrefix,
    UpdateGateLogger onWarn = _defaultLogger,
  }) async {
    if (kIsWeb) return UpdateGateResult.none;

    final String platform;
    if (Platform.isIOS) {
      platform = 'ios';
    } else if (Platform.isAndroid) {
      platform = 'android';
    } else {
      return UpdateGateResult.none;
    }

    final keyPrefix = '${appPrefix}_${platform}_';
    final defaults = <String, String>{
      for (final suffix in _keySuffixes)
        '$keyPrefix$suffix': suffix.endsWith('version') ? '0.0.0' : '',
    };

    final remoteConfig = FirebaseRemoteConfig.instance;
    try {
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval:
              kDebugMode ? Duration.zero : const Duration(hours: 1),
        ),
      );
      await remoteConfig.setDefaults(defaults);
      await remoteConfig.fetchAndActivate();
    } catch (e) {
      onWarn('Remote Config fetch failed, skipping update gate', error: e);
      return UpdateGateResult.none;
    }

    final minSupported = remoteConfig.getString(
      '${keyPrefix}min_supported_version',
    );
    final latest = remoteConfig.getString('${keyPrefix}latest_version');

    PackageInfo info;
    try {
      info = await PackageInfo.fromPlatform();
    } catch (e) {
      onWarn('PackageInfo lookup failed, skipping update gate', error: e);
      return UpdateGateResult.none;
    }

    final status = evaluateUpdate(
      currentVersion: info.version,
      minSupportedVersion: minSupported,
      latestVersion: latest,
    );

    if (status == UpdateStatus.none) return UpdateGateResult.none;

    return UpdateGateResult(
      status: status,
      message: remoteConfig.getString('${keyPrefix}update_message'),
      updateUrl: remoteConfig.getString('${keyPrefix}update_url'),
    );
  }
}
