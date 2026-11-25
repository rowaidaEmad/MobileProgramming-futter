import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

// Opens the Wikipedia page of a country in the phone's browser.
class WikipediaLauncher {
  static Future<void> open(String countryName) async {
    // Special:Search jumps straight to the article when the name matches,
    // and shows search results when it doesn't (e.g. "Korea (Republic of)").
    final url = Uri.parse(
      'https://en.wikipedia.org/wiki/Special:Search?search=${Uri.encodeComponent(countryName)}',
    );

    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Wikipedia: $e');
    }
  }
}
