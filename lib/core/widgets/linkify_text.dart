import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LinkifyText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextStyle? linkStyle;
  final TextAlign textAlign;
  final TextDirection? textDirection;

  const LinkifyText({
    super.key,
    required this.text,
    this.style,
    this.linkStyle,
    this.textAlign = TextAlign.start,
    this.textDirection,
  });

  static const String _urlPattern =
      r'((https?:\/\/)?([a-zA-Z0-9.-]+\.[a-zA-Z]{2,})(:[0-9]{1,5})?(\/\S*)?)';
  static final RegExp _urlRegex = RegExp(_urlPattern);

  Future<void> _launchUrl(String url) async {
    try {
      String formattedUrl = url.trim();
      if (!formattedUrl.startsWith('http://') &&
          !formattedUrl.startsWith('https://')) {
        formattedUrl = 'https://$formattedUrl';
      }
      final uri = Uri.parse(formattedUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback: Just try to launch it anyway with default mode
        debugPrint(
          'canLaunchUrl returned false for $formattedUrl, trying fallback...',
        );
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
    }
  }

  List<TextSpan> _parseText(BuildContext context) {
    final List<TextSpan> spans = [];
    int start = 0;

    final Iterable<RegExpMatch> matches = _urlRegex.allMatches(text);

    for (final RegExpMatch match in matches) {
      // Add text before the match
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }

      // Add the link
      final String url = match.group(0)!;
      spans.add(
        TextSpan(
          text: url,
          style:
              linkStyle ??
              TextStyle(
                color: Theme.of(context).primaryColor,
                decoration: TextDecoration.underline,
              ),
          recognizer: TapGestureRecognizer()..onTap = () => _launchUrl(url),
        ),
      );

      start = match.end;
    }

    // Add remaining text
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: textAlign,
      textDirection: textDirection,
      text: TextSpan(
        style: style ?? DefaultTextStyle.of(context).style,
        children: _parseText(context),
      ),
    );
  }
}
