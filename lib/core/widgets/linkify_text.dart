import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

enum LinkType { url, email, phone }

class _LinkMatch {
  final String text;
  final LinkType type;
  final int start;
  final int end;

  const _LinkMatch({
    required this.text,
    required this.type,
    required this.start,
    required this.end,
  });
}

class LinkifyText extends StatefulWidget {
  final String text;

  final TextStyle? style;
  final TextStyle? linkStyle;
  final void Function(String raw, LinkType type)? onLinkTap;
  final TextAlign textAlign;
  final TextDirection? textDirection;
  final int? maxLines;
  final TextOverflow overflow;

  const LinkifyText({
    super.key,
    required this.text,
    this.style,
    this.linkStyle,
    this.onLinkTap,
    this.textAlign = TextAlign.start,
    this.textDirection,
    this.maxLines,
    this.overflow = TextOverflow.clip,
  });

  @override
  State<LinkifyText> createState() => _LinkifyTextState();
}

class _LinkifyTextState extends State<LinkifyText> {
  final List<TapGestureRecognizer> _recognizers = [];

  static final RegExp _emailRegex = RegExp(
    r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}',
  );

  static final RegExp _phoneRegex = RegExp(r'(\+?[\d\s\-().]{7,20}\d)');
  static final RegExp _urlRegex = RegExp(
    r'((https?:\/\/|www\.)[^\s/$.?#].[^\s]*'
    r'|[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?'
    r'\.[a-zA-Z]{2,}' // bare domain
    r'(:[0-9]{1,5})?' // optional port
    r'(\/[^\s]*)?)', // optional path
    caseSensitive: false,
  );

  List<_LinkMatch> _parse(String text) {
    final List<_LinkMatch> matches = [];

    void addMatches(RegExp regex, LinkType type) {
      for (final m in regex.allMatches(text)) {
        final raw = m.group(0)!.trim();
        if (raw.isEmpty) continue;

        if (type == LinkType.url &&
            !raw.contains('//') &&
            !raw.startsWith('www.')) {
          final parts = raw.split('.');
          if (parts.last.length < 2 || parts.first.length < 2) continue;
          const abbreviations = {'e.g', 'i.e', 'etc', 'vs', 'no'};
          if (abbreviations.contains(raw.toLowerCase().replaceAll('.', ''))) {
            continue;
          }
        }

        matches.add(
          _LinkMatch(
            text: raw,
            type: type,
            start: m.start,
            end: m.start + raw.length,
          ),
        );
      }
    }

    addMatches(_emailRegex, LinkType.email);
    addMatches(_urlRegex, LinkType.url);
    addMatches(_phoneRegex, LinkType.phone);
    matches.sort((a, b) {
      final cmp = a.start.compareTo(b.start);
      return cmp != 0 ? cmp : b.end.compareTo(a.end);
    });

    final List<_LinkMatch> deduped = [];
    int cursor = 0;
    for (final m in matches) {
      if (m.start >= cursor) {
        deduped.add(m);
        cursor = m.end;
      }
    }

    return deduped;
  }

  Future<void> _launch(String raw, LinkType type) async {
    if (widget.onLinkTap != null) {
      widget.onLinkTap!(raw, type);
      return;
    }

    late final String uriString;
    switch (type) {
      case LinkType.email:
        uriString = 'mailto:$raw';
      case LinkType.phone:
        final digits = raw.replaceAll(RegExp(r'[^\d+]'), '');
        uriString = 'tel:$digits';
      case LinkType.url:
        if (raw.startsWith('http://') || raw.startsWith('https://')) {
          uriString = raw;
        } else {
          uriString = 'https://$raw';
        }
    }

    final uri = Uri.tryParse(uriString);
    if (uri == null) return;

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  List<InlineSpan> _buildSpans(BuildContext context) {
    _disposeRecognizers();

    final TextStyle effectiveLinkStyle =
        widget.linkStyle ??
        TextStyle(
          color: Theme.of(context).colorScheme.primary,
          decoration: TextDecoration.underline,
          decorationColor: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        );

    final List<InlineSpan> spans = [];
    final parsed = _parse(widget.text);
    int cursor = 0;
    for (final match in parsed) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: widget.text.substring(cursor, match.start)));
      }
      final recognizer =
          TapGestureRecognizer()..onTap = () => _launch(match.text, match.type);
      _recognizers.add(recognizer);

      spans.add(
        TextSpan(
          text: match.text,
          style: effectiveLinkStyle,
          recognizer: recognizer,
          semanticsLabel: _semanticsLabel(match),
        ),
      );

      cursor = match.end;
    }
    if (cursor < widget.text.length) {
      spans.add(TextSpan(text: widget.text.substring(cursor)));
    }
    return spans;
  }

  String _semanticsLabel(_LinkMatch match) {
    switch (match.type) {
      case LinkType.email:
        return 'Email ${match.text}';
      case LinkType.phone:
        return 'Phone ${match.text}';
      case LinkType.url:
        return 'Link ${match.text}';
    }
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      text: TextSpan(
        style: widget.style ?? DefaultTextStyle.of(context).style,
        children: _buildSpans(context),
      ),
    );
  }
}
