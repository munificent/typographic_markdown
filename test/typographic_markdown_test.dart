import 'package:markdown/markdown.dart';
import 'package:test/test.dart';

import 'package:typographic_markdown/typographic_markdown.dart';

void main() {
  group(EllipseSyntax, () {
    testMarkdown('a..b', 'a..b');
    testMarkdown('a...b', 'a…b');
    testMarkdown('a....b', 'a….b');
    testMarkdown('a... b', 'a… b');
    testMarkdown('...', '…');
    testMarkdown('a\n...', 'a\n…');
    testMarkdown('a...\n', 'a…');
  });

  group(EmDashSyntax, () {
    testMarkdown('a -- b', 'a—b');
    testMarkdown('a\n-- b', 'a—b');
    testMarkdown('a --\nb', 'a—b');
    testMarkdown('a--b', 'a--b');
  });

  group(ApostropheSyntax, () {
    group('letters and whitespace', () {
      testMarkdown("a 'chars' b", 'a ‘chars’ b');
      testMarkdown("a 'CAPS' b", 'a ‘CAPS’ b');
      testMarkdown("'ends'", '‘ends’');
      testMarkdown("\n'line'\n", '‘line’');
    });

    group('contractions', () {
      testMarkdown("the '80s", 'the ’80s');
      testMarkdown("<b>a</b>'s", '<b>a</b>’s');
      testMarkdown("C++'s", 'C++’s');
      testMarkdown("`code`'s", '<code>code</code>’s');
    });

    group('punctuation', () {
      testMarkdown("a 'b.' c", 'a ‘b.’ c');
      testMarkdown("a 'b!' c", 'a ‘b!’ c');
      testMarkdown("a 'b?' c", 'a ‘b?’ c');
      testMarkdown("a 'b,' c", 'a ‘b,’ c');
      testMarkdown("a 'b;' c", 'a ‘b;’ c');
      testMarkdown("a 'b:' c", 'a ‘b:’ c');

      testMarkdown("a 'b'. c", 'a ‘b’. c');
      testMarkdown("a 'b'! c", 'a ‘b’! c');
      testMarkdown("a 'b'? c", 'a ‘b’? c');
      testMarkdown("a 'b', c", 'a ‘b’, c');
      testMarkdown("a 'b'; c", 'a ‘b’; c');
      testMarkdown("a 'b': c", 'a ‘b’: c');

      testMarkdown("a '@#%' c", 'a ‘@#%’ c');
      testMarkdown("a 'b'—c", 'a ‘b’—c');
    });

    group('markdown', () {
      testMarkdown("a '*b*' c", 'a ‘<em>b</em>’ c');
      testMarkdown("a *'b'* c", 'a <em>‘b’</em> c');
      testMarkdown("a '_b_' c", 'a ‘<em>b</em>’ c');
      testMarkdown("a _'b'_ c", 'a <em>‘b’</em> c');
      testMarkdown("a '`b`' c", 'a ‘<code>b</code>’ c');
      testMarkdown("a `'b'` c", "a <code>'b'</code> c");
    });

    group('tags', () {
      testMarkdown("a '<b>b</b>' c", 'a ‘<b>b</b>’ c');
      testMarkdown("a <b>'b'</b> c", 'a <b>‘b’</b> c');

      testMarkdown("a '<b>b</b>'. c", 'a ‘<b>b</b>’. c');
      testMarkdown("a <b>'b.'</b> c", 'a <b>‘b.’</b> c');
    });
  });

  group(QuoteSyntax, () {
    group('letters and whitespace', () {
      testMarkdown('a "chars" b', 'a “chars” b');
      testMarkdown('a "CAPS" b', 'a “CAPS” b');
      testMarkdown('"ends"', '“ends”');
      testMarkdown('\n"line"\n', '“line”');
    });

    group('punctuation', () {
      testMarkdown('a "b." c', 'a “b.” c');
      testMarkdown('a "b!" c', 'a “b!” c');
      testMarkdown('a "b?" c', 'a “b?” c');
      testMarkdown('a "b," c', 'a “b,” c');
      testMarkdown('a "b;" c', 'a “b;” c');
      testMarkdown('a "b:" c', 'a “b:” c');

      testMarkdown('a "b". c', 'a “b”. c');
      testMarkdown('a "b"! c', 'a “b”! c');
      testMarkdown('a "b"? c', 'a “b”? c');
      testMarkdown('a "b", c', 'a “b”, c');
      testMarkdown('a "b"; c', 'a “b”; c');
      testMarkdown('a "b": c', 'a “b”: c');

      testMarkdown('a "@#%" c', 'a “@#%” c');
      testMarkdown('a "b"—c', 'a “b”—c');
    });

    group('markdown', () {
      testMarkdown('a "*b*" c', 'a “<em>b</em>” c');
      testMarkdown('a *"b"* c', 'a <em>“b”</em> c');
      testMarkdown('a "_b_" c', 'a “<em>b</em>” c');
      testMarkdown('a _"b"_ c', 'a <em>“b”</em> c');
      testMarkdown('a "`b`" c', 'a “<code>b</code>” c');
      testMarkdown('a `"b"` c', 'a <code>&quot;b&quot;</code> c');
    });

    group('tags', () {
      testMarkdown('a "<b>b</b>" c', 'a “<b>b</b>” c');
      testMarkdown('a <b>"b"</b> c', 'a <b>“b”</b> c');

      testMarkdown('a "<b>b</b>". c', 'a “<b>b</b>”. c');
      testMarkdown('a <b>"b."</b> c', 'a <b>“b.”</b> c');
    });
  });
}

void testMarkdown(String markdown, String html) {
  test("'${markdown.replaceAll('\n', '\\n')}'", () {
    var document = Document(
      inlineSyntaxes: allSyntaxes,
      extensionSet: ExtensionSet.gitHubFlavored,
    );
    var ast = document.parseLines(markdown.split('\n'));
    var result = HtmlRenderer().render(ast);
    expect(result, startsWith('<p>'));
    expect(result, endsWith('</p>'));
    result = result.substring(3, result.length - 4);
    expect(result, html);
  });
}
