import 'package:url_launcher/url_launcher.dart';

class LauncherService {
  static final LauncherService _instance = LauncherService._internal();
  factory LauncherService() => _instance;
  LauncherService._internal();

  /// Extract the YouTube Video ID from a standard/short YouTube URL
  String? extractYoutubeVideoId(String url) {
    final regExp = RegExp(
      r'^.*(youtu.be\/|v\/|u\/\w\/|embed\/|watch\?v=|\&v=)([^#\&\?]*).*',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(url);
    if (match != null && match.groupCount >= 2) {
      final id = match.group(2);
      if (id != null && id.length == 11) {
        return id;
      }
    }
    return null;
  }

  /// Launch link or deep-link video
  Future<void> launchLink(String url) async {
    final videoId = extractYoutubeVideoId(url);

    if (videoId != null) {
      final nativeUri = Uri.parse('youtube://www.youtube.com/watch?v=$videoId');
      final webUri = Uri.parse('https://www.youtube.com/watch?v=$videoId');

      try {
        // Attempt to launch via the native app schema first
        final launched = await launchUrl(
          nativeUri,
          mode: LaunchMode.externalNonBrowserApplication,
        );
        if (!launched) {
          // Fallback to web browser structure
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
        }
      } catch (e) {
        // Fallback if native fails
        try {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
        } catch (_) {
          throw Exception('Could not launch video URL: $url');
        }
      }
    } else {
      // General links (non-youtube doc resources)
      final uri = Uri.parse(url);
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        throw Exception('Could not launch URL: $url');
      }
    }
  }
}
