import 'package:test/test.dart';

import 'package:typographic_markdown/typographic_markdown.dart';

void main() {
  group(EllipseSyntax, () {
    testParseInline('a..b', 'a..b');
    testParseInline('a...b', 'a…b');
    testParseInline('a....b', 'a….b');
    testParseInline('a... b', 'a… b');
    testParseInline('...', '…');
  });

  group(EmDashSyntax, () {
    testParseInline('a -- b', 'a—b');
    testParseInline('a--b', 'a--b');
  });

  group(ApostropheSyntax, () {
    group('letters and whitespace', () {
      testParseInline("a 'chars' b", 'a ‘chars’ b');
      testParseInline("a 'CAPS' b", 'a ‘CAPS’ b');
      testParseInline("'ends'", '‘ends’');
    });

    group('contractions', () {
      testParseInline("the '80s", 'the ’80s');
      testParseInline("<b>a</b>'s", '<b>a</b>’s');
      testParseInline("C++'s", 'C++’s');
      testParseInline("`code`'s", '<code>code</code>’s');
    });

    group('punctuation', () {
      testParseInline("a 'b.' c", 'a ‘b.’ c');
      testParseInline("a 'b!' c", 'a ‘b!’ c');
      testParseInline("a 'b?' c", 'a ‘b?’ c');
      testParseInline("a 'b,' c", 'a ‘b,’ c');
      testParseInline("a 'b;' c", 'a ‘b;’ c');
      testParseInline("a 'b:' c", 'a ‘b:’ c');

      testParseInline("a 'b'. c", 'a ‘b’. c');
      testParseInline("a 'b'! c", 'a ‘b’! c');
      testParseInline("a 'b'? c", 'a ‘b’? c');
      testParseInline("a 'b', c", 'a ‘b’, c');
      testParseInline("a 'b'; c", 'a ‘b’; c');
      testParseInline("a 'b': c", 'a ‘b’: c');

      testParseInline("a '@#%' c", 'a ‘@#%’ c');
      testParseInline("a 'b'—c", 'a ‘b’—c');
    });

    group('markdown', () {
      testParseInline("a '*b*' c", 'a ‘<em>b</em>’ c');
      testParseInline("a *'b'* c", 'a <em>‘b’</em> c');
      testParseInline("a '_b_' c", 'a ‘<em>b</em>’ c');
      testParseInline("a _'b'_ c", 'a <em>‘b’</em> c');
      testParseInline("a '`b`' c", 'a ‘<code>b</code>’ c');
      testParseInline("a `'b'` c", "a <code>'b'</code> c");
    });

    group('tags', () {
      testParseInline("a '<b>b</b>' c", 'a ‘<b>b</b>’ c');
      testParseInline("a <b>'b'</b> c", 'a <b>‘b’</b> c');

      testParseInline("a '<b>b</b>'. c", 'a ‘<b>b</b>’. c');
      testParseInline("a <b>'b.'</b> c", 'a <b>‘b.’</b> c');
    });
  });

  group(QuoteSyntax, () {
    group('letters and whitespace', () {
      testParseInline('a "chars" b', 'a “chars” b');
      testParseInline('a "CAPS" b', 'a “CAPS” b');
      testParseInline('"ends"', '“ends”');
    });

    group('punctuation', () {
      testParseInline('a "b." c', 'a “b.” c');
      testParseInline('a "b!" c', 'a “b!” c');
      testParseInline('a "b?" c', 'a “b?” c');
      testParseInline('a "b," c', 'a “b,” c');
      testParseInline('a "b;" c', 'a “b;” c');
      testParseInline('a "b:" c', 'a “b:” c');

      testParseInline('a "b". c', 'a “b”. c');
      testParseInline('a "b"! c', 'a “b”! c');
      testParseInline('a "b"? c', 'a “b”? c');
      testParseInline('a "b", c', 'a “b”, c');
      testParseInline('a "b"; c', 'a “b”; c');
      testParseInline('a "b": c', 'a “b”: c');

      testParseInline('a "@#%" c', 'a “@#%” c');
      testParseInline('a "b"—c', 'a “b”—c');
    });

    group('markdown', () {
      testParseInline('a "*b*" c', 'a “<em>b</em>” c');
      testParseInline('a *"b"* c', 'a <em>“b”</em> c');
      testParseInline('a "_b_" c', 'a “<em>b</em>” c');
      testParseInline('a _"b"_ c', 'a <em>“b”</em> c');
      testParseInline('a "`b`" c', 'a “<code>b</code>” c');
      testParseInline('a `"b"` c', 'a <code>&quot;b&quot;</code> c');
    });

    group('tags', () {
      testParseInline('a "<b>b</b>" c', 'a “<b>b</b>” c');
      testParseInline('a <b>"b"</b> c', 'a <b>“b”</b> c');

      testParseInline('a "<b>b</b>". c', 'a “<b>b</b>”. c');
      testParseInline('a <b>"b."</b> c', 'a <b>“b.”</b> c');
    });
  });
}

void testParseInline(String input, String expected) {
  test("'${input.replaceAll('\n', '\\n')}'", () {
    var output = parseInline(input);
    expect(output, expected);
  });
}
