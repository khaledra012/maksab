import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maksab/core/widgets/linkify_text.dart';

void main() {
  testWidgets('LinkifyText detects and linkifies URLs', (
    WidgetTester tester,
  ) async {
    const String text = 'Check out https://google.com for more info.';

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LinkifyText(text: text))),
    );

    // Verify it renders RichText
    expect(find.byType(RichText), findsOneWidget);

    final RichText richText = tester.widget<RichText>(find.byType(RichText));
    final TextSpan textSpan = richText.text as TextSpan;

    // Check children
    expect(
      textSpan.children!.length,
      3,
    ); // 'Check out ', 'https://google.com', ' for more info.'

    final TextSpan linkSpan = textSpan.children![1] as TextSpan;
    expect(linkSpan.text, 'https://google.com');
    expect(linkSpan.recognizer, isA<TapGestureRecognizer>());
  });

  testWidgets('LinkifyText handles multiple links', (
    WidgetTester tester,
  ) async {
    const String text = 'Visit google.com and facebook.com';

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LinkifyText(text: text))),
    );

    final RichText richText = tester.widget<RichText>(find.byType(RichText));
    final TextSpan textSpan = richText.text as TextSpan;

    // 'Visit ', 'google.com', ' and ', 'facebook.com'
    expect(textSpan.children!.length, 4);
    expect((textSpan.children![1] as TextSpan).text, 'google.com');
    expect((textSpan.children![3] as TextSpan).text, 'facebook.com');
  });
}
