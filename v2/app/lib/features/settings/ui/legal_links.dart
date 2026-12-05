import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Public Notion pages for the legal documents. Paste each page's
/// "Share → Publish → Site" link (`https://<name>.notion.site/...`).
/// Leave empty to show the copy bundled in assets/docs/ instead.
const String kTermsUrl = '';
const String kPrivacyPolicyUrl = '';

/// Opens [url] in a Chrome Custom Tab (stays inside the app, back returns
/// here). Falls back to [fallback] when no URL is set or nothing can open it.
Future<void> openLegalPage(BuildContext context, {required String url, required VoidCallback fallback}) async {
  final uri = Uri.tryParse(url);
  if (url.isEmpty || uri == null || !uri.hasScheme) {
    fallback();
    return;
  }
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) fallback();
}
