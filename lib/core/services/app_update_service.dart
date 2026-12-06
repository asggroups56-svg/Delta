import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:my_template/core/custom_widgets/app_update_dialog.dart';

class AppUpdateInfo {
  final String currentVersion;
  final String storeVersion;
  final String storeUrl;
  final String? releaseNotes;

  const AppUpdateInfo({
    required this.currentVersion,
    required this.storeVersion,
    required this.storeUrl,
    this.releaseNotes,
  });
}

class AppUpdateService {
  AppUpdateService._();

  static const String _appStoreId = '6820002564';
  static const String _defaultStoreUrl =
      'https://apps.apple.com/sa/app/deltasg/id6820002564';
  static const String _fallbackVersion = '12.6.0';
  static const MethodChannel _channel = MethodChannel('delta/app_update');

  static bool _hasCheckedThisSession = false;

  static Future<String> _getCurrentVersion() async {
    if (Platform.isIOS) {
      try {
        final v = await _channel.invokeMethod<String>('getAppVersion');
        if (v != null && v.trim().isNotEmpty) return v.trim();
      } catch (_) {}
    }
    return _fallbackVersion;
  }

  static Future<bool> openStoreUrl(String url) async {
    if (Platform.isIOS) {
      try {
        final opened = await _channel.invokeMethod<bool>(
          'openStoreUrl',
          {'url': url},
        );
        return opened ?? false;
      } catch (_) {}
    }
    return false;
  }

  static Future<AppUpdateInfo?> checkForUpdate() async {
    final currentVersion = await _getCurrentVersion();

    if (Platform.isIOS) {
      try {
        final ts = DateTime.now().millisecondsSinceEpoch;
        var app = await _fetchItunesApp(
          'https://itunes.apple.com/lookup?id=$_appStoreId&country=sa&timestamp=$ts',
        );
        app ??= await _fetchItunesApp(
          'https://itunes.apple.com/lookup?id=$_appStoreId&timestamp=$ts',
        );
        if (app == null) return null;

        final storeVersion = (app['version'] ?? '').toString().trim();
        final rawUrl = (app['trackViewUrl'] ?? '').toString().trim();
        final trackViewUrl = rawUrl.isNotEmpty ? rawUrl : _defaultStoreUrl;
        final releaseNotes = (app['releaseNotes'] as String?)?.trim();

        if (storeVersion.isEmpty) return null;
        if (!_isNewerVersion(storeVersion, currentVersion)) return null;

        return AppUpdateInfo(
          currentVersion: currentVersion,
          storeVersion: storeVersion,
          storeUrl: trackViewUrl,
          releaseNotes:
              (releaseNotes != null && releaseNotes.isNotEmpty)
                  ? releaseNotes
                  : null,
        );
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  static Future<Map<String, dynamic>?> _fetchItunesApp(String url) async {
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 6));
    if (response.statusCode != 200) return null;

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) return null;
    final results = decoded['results'];
    if (results is! List || results.isEmpty) return null;

    final first = results.first;
    return first is Map<String, dynamic> ? first : null;
  }

  static Future<void> checkAndShowUpdateDialog(
    BuildContext context, {
    bool force = false,
  }) async {
    if (!force && _hasCheckedThisSession) return;
    _hasCheckedThisSession = true;

    final info = await checkForUpdate();
    if (info == null || !context.mounted) return;

    await AppUpdateDialog.show(context, info: info);
  }

  /// Compares semantic versions like `12.7.0` > `12.6.0`.
  static bool _isNewerVersion(String store, String current) {
    final storeParts = _parseVersionParts(store);
    final currentParts = _parseVersionParts(current);
    final maxLen = storeParts.length > currentParts.length
        ? storeParts.length
        : currentParts.length;

    for (var i = 0; i < maxLen; i++) {
      final s = i < storeParts.length ? storeParts[i] : 0;
      final c = i < currentParts.length ? currentParts[i] : 0;
      if (s > c) return true;
      if (s < c) return false;
    }
    return false;
  }

  static List<int> _parseVersionParts(String version) {
    final clean = version.split('+').first.trim();
    return clean
        .split('.')
        .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
  }
}
