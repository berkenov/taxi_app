// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import '../constants/app_constants.dart';

String getApiBaseUrl() {
  final meta = html.document.querySelector('meta[name="api-base-url"]');
  final url = meta?.getAttribute('content')?.trim();
  if (url != null && url.isNotEmpty) return url;
  return AppConstants.apiBaseUrl;
}
