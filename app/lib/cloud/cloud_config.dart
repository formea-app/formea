library;

import 'package:flutter/foundation.dart';

const String googleClientId = String.fromEnvironment('FORMEA_GOOGLE_CLIENT_ID');

@immutable
final class CloudConfig {
  CloudConfig({
    required this.backend,
    required this.publishableKey,
    required this.site,
  }) : assert(backend.scheme == 'https' && site.scheme == 'https');

  final Uri backend;

  final String publishableKey;

  final Uri site;

  String get backendOrigin => backend.origin;

  static CloudConfig? resolve({
    String backend = '',
    String key = '',
    String site = '',
    bool switchedOff = false,
    CloudConfig? fallback,
  }) {
    if (switchedOff) return null;
    final given = [backend, key, site].where((v) => v.trim().isNotEmpty);
    if (given.isEmpty) return fallback;
    if (given.length != 3) return null;
    final b = Uri.tryParse(backend.trim());
    final s = Uri.tryParse(site.trim());
    if (b == null || s == null) return null;
    if (b.scheme != 'https' || s.scheme != 'https') return null;
    if (b.host.isEmpty || s.host.isEmpty) return null;
    return CloudConfig(backend: b, publishableKey: key.trim(), site: s);
  }

  CloudConfig servedFrom(Uri page) {
    if (page.scheme != 'https' || page.host.isEmpty) return this;
    final origin = Uri.parse(page.origin);
    if (origin == site) return this;
    return CloudConfig(
      backend: backend,
      publishableKey: publishableKey,
      site: origin,
    );
  }

  static CloudConfig? fromEnvironment() {
    final config = resolve(
      backend: const String.fromEnvironment('FORMEA_CLOUD_BACKEND'),
      key: const String.fromEnvironment('FORMEA_CLOUD_KEY'),
      site: const String.fromEnvironment('FORMEA_CLOUD_SITE'),
      switchedOff: const String.fromEnvironment('FORMEA_CLOUD') == 'off',
    );
    if (config == null || !kIsWeb) return config;
    return config.servedFrom(Uri.base);
  }
}
