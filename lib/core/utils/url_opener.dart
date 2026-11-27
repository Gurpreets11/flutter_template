import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] in an external app (browser, mail client, ...).
/// Returns `false` instead of throwing when nothing can handle it, so
/// callers can show their own fallback.
Future<bool> openExternalUrl(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
