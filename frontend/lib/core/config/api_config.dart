import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../localization/locale_provider.dart';

const _kApiUrlOverrideKey = 'buildbook_api_url_override';

abstract final class ApiConfig {
  /// Pass `--dart-define=API_BASE_URL=https://your-service.up.railway.app/api`
  /// for release/Railway builds.
  static const String envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get defaultBaseUrl {
    if (envBaseUrl.isNotEmpty) return _normalizeUrl(envBaseUrl);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator maps 10.0.2.2 to host machine localhost
      return 'http://10.0.2.2:4000/api';
    }
    return 'http://localhost:4000/api';
  }

  static String _normalizeUrl(String url) {
    var cleaned = url.trim();
    while (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    if (!cleaned.endsWith('/api')) {
      cleaned = '$cleaned/api';
    }
    return cleaned;
  }
}

class ApiBaseUrlNotifier extends Notifier<String> {
  @override
  String build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(_kApiUrlOverrideKey);
    if (saved != null && saved.trim().isNotEmpty) {
      return ApiConfig._normalizeUrl(saved);
    }
    return ApiConfig.defaultBaseUrl;
  }

  Future<void> setUrl(String url) async {
    final normalized = ApiConfig._normalizeUrl(url);
    state = normalized;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kApiUrlOverrideKey, normalized);
  }

  Future<void> resetToDefault() async {
    state = ApiConfig.defaultBaseUrl;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kApiUrlOverrideKey);
  }
}

final apiBaseUrlProvider = NotifierProvider<ApiBaseUrlNotifier, String>(
  ApiBaseUrlNotifier.new,
);
