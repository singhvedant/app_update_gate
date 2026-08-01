enum UpdateStatus { none, optional, forced }

class _Version {
  final int major;
  final int minor;
  final int patch;

  const _Version(this.major, this.minor, this.patch);

  factory _Version.parse(String value) {
    final parts = value.trim().split('.');
    int segment(int index) {
      if (index >= parts.length) return 0;
      return int.tryParse(parts[index]) ?? 0;
    }

    return _Version(segment(0), segment(1), segment(2));
  }

  int compareTo(_Version other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }
}

/// Compares [currentVersion] against [minSupportedVersion] and
/// [latestVersion] (each `major.minor.patch`; missing/malformed segments
/// parse as `0`) and returns whether the app needs a forced or optional
/// update, or none.
UpdateStatus evaluateUpdate({
  required String currentVersion,
  required String minSupportedVersion,
  required String latestVersion,
}) {
  final current = _Version.parse(currentVersion);
  final minSupported = _Version.parse(minSupportedVersion);
  final latest = _Version.parse(latestVersion);

  if (current.compareTo(minSupported) < 0) return UpdateStatus.forced;
  if (current.compareTo(latest) < 0) return UpdateStatus.optional;
  return UpdateStatus.none;
}
