# app_update_gate

Firebase Remote Config-driven force/optional update gate for Flutter apps.

- **Pure version-compare logic** — `evaluateUpdate` takes three
  `major.minor.patch` strings and returns `UpdateStatus.none` /
  `.optional` / `.forced`. No dependencies.
- **`VersionGateService.check`** — fetches Firebase Remote Config, reads
  per-app/per-platform keys, and evaluates the running app's version
  against them. Fails open (`UpdateGateResult.none`) on web, unsupported
  platforms, or any fetch/lookup error — never blocks app startup.
- **Ready-made dialogs** — `showForceUpdateDialog` (non-dismissible, single
  "Update Now" action) and `showOptionalUpdateDialog` ("Later" + "Update
  Now", no dismissal persistence — reappears every launch until the app is
  updated).

## Usage

Requires `firebase_remote_config` to already be initialized (via
`Firebase.initializeApp()`) in the host app.

```dart
import 'package:app_update_gate/app_update_gate.dart';

final gate = await VersionGateService.check(appPrefix: 'frontend');

if (gate.status == UpdateStatus.forced) {
  await showForceUpdateDialog(context, gate);
} else if (gate.status == UpdateStatus.optional) {
  await showOptionalUpdateDialog(context, gate);
}
```

`appPrefix` identifies the consuming app (e.g. `"frontend"`,
`"dashboard"`) and is combined with the platform (`"ios"`/`"android"`) to
read Remote Config keys named:

```
{appPrefix}_{platform}_min_supported_version
{appPrefix}_{platform}_latest_version
{appPrefix}_{platform}_update_message
{appPrefix}_{platform}_update_url
```

Pass `onWarn` to route the service's fetch/lookup-failure logs through
your app's own logger instead of the `debugPrint` default:

```dart
await VersionGateService.check(
  appPrefix: 'frontend',
  onWarn: (message, {error}) => AppLogger.warn(message, data: {'error': '$error'}),
);
```
