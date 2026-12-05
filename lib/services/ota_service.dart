import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';

class OtaManifest {
  final String version;
  final String releaseUrl;
  final DateTime publishedAt;
  final OtaPlatformManifest platforms;
  final String changelog;
  final bool mandatory;
  final String signature;

  OtaManifest({
    required this.version,
    required this.releaseUrl,
    required this.publishedAt,
    required this.platforms,
    required this.changelog,
    required this.mandatory,
    required this.signature,
  });

  factory OtaManifest.fromJson(Map<String, dynamic> json) => OtaManifest(
    version: json['version'] as String,
    releaseUrl: json['release_url'] as String,
    publishedAt: DateTime.parse(json['published_at'] as String),
    platforms: OtaPlatformManifest.fromJson(json['platforms'] as Map<String, dynamic>),
    changelog: json['changelog'] as String? ?? '',
    mandatory: json['mandatory'] as bool? ?? false,
    signature: json['signature'] as String? ?? '',
  );
}

class OtaPlatformManifest {
  final OtaWindowsManifest windows;
  final OtaAndroidManifest android;

  OtaPlatformManifest({
    required this.windows,
    required this.android,
  });

  factory OtaPlatformManifest.fromJson(Map<String, dynamic> json) => OtaPlatformManifest(
    windows: OtaWindowsManifest.fromJson(json['windows'] as Map<String, dynamic>),
    android: OtaAndroidManifest.fromJson(json['android'] as Map<String, dynamic>),
  );
}

class OtaWindowsManifest {
  final String url;
  final String filename;
  final List<String> launchers;
  final String minVersion;

  OtaWindowsManifest({
    required this.url,
    required this.filename,
    required this.launchers,
    required this.minVersion,
  });

  factory OtaWindowsManifest.fromJson(Map<String, dynamic> json) => OtaWindowsManifest(
    url: json['url'] as String,
    filename: json['filename'] as String,
    launchers: (json['launchers'] as List).cast<String>(),
    minVersion: json['min_version'] as String,
  );
}

class OtaAndroidManifest {
  final OtaAndroidAbiManifest arm64_v8a;
  final OtaAndroidAbiManifest armeabi_v7a;
  final OtaAndroidAbiManifest x86_64;

  OtaAndroidManifest({
    required this.arm64_v8a,
    required this.armeabi_v7a,
    required this.x86_64,
  });

  factory OtaAndroidManifest.fromJson(Map<String, dynamic> json) => OtaAndroidManifest(
    arm64_v8a: OtaAndroidAbiManifest.fromJson(json['arm64_v8a'] as Map<String, dynamic>),
    armeabi_v7a: OtaAndroidAbiManifest.fromJson(json['armeabi_v7a'] as Map<String, dynamic>),
    x86_64: OtaAndroidAbiManifest.fromJson(json['x86_64'] as Map<String, dynamic>),
  );
}

class OtaAndroidAbiManifest {
  final String url;
  final String filename;
  final int minApi;

  OtaAndroidAbiManifest({
    required this.url,
    required this.filename,
    required this.minApi,
  });

  factory OtaAndroidAbiManifest.fromJson(Map<String, dynamic> json) => OtaAndroidAbiManifest(
    url: json['url'] as String,
    filename: json['filename'] as String,
    minApi: json['min_api'] as int,
  );
}

class OtaService {
  static const String _manifestUrl = 'https://raw.githubusercontent.com/papayasds-ai/POS/ota-manifest/ota_manifest.json';
  static const String _storageKey = 'last_update_check';
  static const String _skippedVersionKey = 'skipped_version';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final http.Client _httpClient = http.Client();

  /// Check for updates from OTA manifest
  Future<OtaUpdateResult> checkForUpdates() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // Fetch manifest
      final response = await _httpClient.get(Uri.parse(_manifestUrl));
      if (response.statusCode != 200) {
        return OtaUpdateResult.error('Failed to fetch manifest: ${response.statusCode}');
      }

      final manifest = OtaManifest.fromJson(json.decode(response.body));

      // Check if we already skipped this version
      final skippedVersion = await _storage.read(key: _skippedVersionKey);
      if (skippedVersion == manifest.version && !manifest.mandatory) {
        return OtaUpdateResult.noUpdate('Version ${manifest.version} was skipped');
      }

      // Compare versions
      final comparison = _compareVersions(currentVersion, manifest.version.replaceFirst('v', ''));
      if (comparison >= 0) {
        return OtaUpdateResult.noUpdate('Already on latest version ($currentVersion)');
      }

      // Determine platform-specific update
      final platformInfo = _getPlatformUpdateInfo(manifest);

      return OtaUpdateResult.updateAvailable(
        currentVersion: currentVersion,
        newVersion: manifest.version,
        manifest: manifest,
        platformInfo: platformInfo,
        isMandatory: manifest.mandatory,
      );
    } catch (e) {
      return OtaUpdateResult.error('Update check failed: $e');
    }
  }

  /// Get platform-specific update information
  OtaPlatformUpdateInfo _getPlatformUpdateInfo(OtaManifest manifest) {
    // Windows
    if (manifest.platforms.windows.url.isNotEmpty) {
      return OtaPlatformUpdateInfo(
        platform: 'windows',
        downloadUrl: manifest.platforms.windows.url,
        filename: manifest.platforms.windows.filename,
        installInstructions: 'Run install.bat after download, or replace the existing executable.',
      );
    }

    // Android - determine ABI
    // This would need platform-specific logic in the app
    return OtaPlatformUpdateInfo(
      platform: 'android',
      downloadUrl: manifest.platforms.android.arm64_v8a.url,
      filename: manifest.platforms.android.arm64_v8a.filename,
      installInstructions: 'Enable "Install from unknown sources" and install the APK.',
    );
  }

  /// Compare semantic versions (returns -1 if a < b, 0 if equal, 1 if a > b)
  int _compareVersions(String a, String b) {
    final aParts = a.split('.').map(int.tryParse).map((e) => e ?? 0).toList();
    final bParts = b.split('.').map(int.tryParse).map((e) => e ?? 0).toList();

    final maxLen = aParts.length > bParts.length ? aParts.length : bParts.length;
    for (int i = 0; i < maxLen; i++) {
      final aVal = i < aParts.length ? aParts[i] : 0;
      final bVal = i < bParts.length ? bParts[i] : 0;
      if (aVal < bVal) return -1;
      if (aVal > bVal) return 1;
    }
    return 0;
  }

  /// Launch update download/install
  Future<void> launchUpdate(OtaPlatformUpdateInfo info) async {
    final uri = Uri.parse(info.downloadUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Skip this version (for non-mandatory updates)
  Future<void> skipVersion(String version) async {
    await _storage.write(key: _skippedVersionKey, value: version);
  }

  /// Record last check time
  Future<void> _recordCheck() async {
    await _storage.write(key: _storageKey, value: DateTime.now().toIso8601String());
  }

  /// Get last check time
  Future<DateTime?> getLastCheckTime() async {
    final value = await _storage.read(key: _storageKey);
    if (value != null) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  void dispose() {
    _httpClient.close();
  }
}

class OtaUpdateResult {
  final bool hasUpdate;
  final String? currentVersion;
  final String? newVersion;
  final OtaManifest? manifest;
  final OtaPlatformUpdateInfo? platformInfo;
  final bool isMandatory;
  final String? error;
  final String? message;

  OtaUpdateResult._({
    required this.hasUpdate,
    this.currentVersion,
    this.newVersion,
    this.manifest,
    this.platformInfo,
    this.isMandatory = false,
    this.error,
    this.message,
  });

  factory OtaUpdateResult.updateAvailable({
    required String currentVersion,
    required String newVersion,
    required OtaManifest manifest,
    required OtaPlatformUpdateInfo platformInfo,
    required bool isMandatory,
  }) = OtaUpdateAvailable;

  factory OtaUpdateResult.noUpdate(String message) = OtaUpdateNoUpdate;

  factory OtaUpdateResult.error(String error) = OtaUpdateError;
}

class OtaUpdateAvailable extends OtaUpdateResult {
  OtaUpdateAvailable({
    required String currentVersion,
    required String newVersion,
    required OtaManifest manifest,
    required OtaPlatformUpdateInfo platformInfo,
    required bool isMandatory,
  }) : super._(
    hasUpdate: true,
    currentVersion: currentVersion,
    newVersion: newVersion,
    manifest: manifest,
    platformInfo: platformInfo,
    isMandatory: isMandatory,
  );
}

class OtaUpdateNoUpdate extends OtaUpdateResult {
  OtaUpdateNoUpdate(String message) : super._(
    hasUpdate: false,
    message: message,
  );
}

class OtaUpdateError extends OtaUpdateResult {
  OtaUpdateError(String error) : super._(
    hasUpdate: false,
    error: error,
  );
}

class OtaPlatformUpdateInfo {
  final String platform;
  final String downloadUrl;
  final String filename;
  final String installInstructions;

  OtaPlatformUpdateInfo({
    required this.platform,
    required this.downloadUrl,
    required this.filename,
    required this.installInstructions,
  });
}