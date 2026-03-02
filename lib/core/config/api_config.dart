import 'api_config_stub.dart'
    if (dart.library.html) 'api_config_web.dart' as impl;

/// URL API — для PWA берётся из meta[name="api-base-url"] или дефолт
String get apiBaseUrl => impl.getApiBaseUrl();
