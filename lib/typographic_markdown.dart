import 'package:charcode/ascii.dart';
import 'package:charcode/charcode.dart';
import 'package:markdown/markdown.dart';

/// All extensions provided by this package.
final List<InlineSyntax> allSyntaxes = [
  EmDashSyntax(),
  EllipseSyntax(),
  ApostropheSyntax(),
  QuoteSyntax(),
];

final _document = Document(
  inlineSyntaxes: allSyntaxes,
  extensionSet: ExtensionSet.gitHubFlavored,
);

String parseInline(String input) {
  var ast = _document.parseInline(input);
  return HtmlRenderer().render(ast);
}

/// Converts `...` to an ellipsis (`…`).
///
/// A Unicode ellipsis character is not the ideal output if the goal is to
/// visually match *The Chicago Manual of Style*. CMOS recommends full spaces
/// between each dot (`. . .`), which is wider than the ellipsis character in
/// most Unicode fonts. A future release of this package may remedy this
/// grievous oversight.
class EllipseSyntax extends InlineSyntax {
  EllipseSyntax() : super(r'\.\.\.', startCharacter: $dot);

  @override
  bool onMatch(InlineParser parser, Match match) {
    parser.addNode(Text('…'));
    return true;
  }
}

/// Converts ` -- `, a double hyphen with some kind of whitespace on either
/// side to an em dash (`—`). This is different from SmartyPants, which uses a
/// triple-dash for em dashes and double-dash for en dashes. I find en dashes
/// are so rare that I would rather use ` -- ` for an em dash and write the
/// Unicode character for an en dash explicitly.
class EmDashSyntax extends InlineSyntax {
  EmDashSyntax() : super(r'\s--\s');

  @override
  bool onMatch(InlineParser parser, Match match) {
    parser.addNode(Text('—'));
    return true;
  }
}

/// Converts plain "'" apostrophe characters to left (`‘`) and right (`’`)
/// characters as appropriate.
///
/// The parser is as simple and stateless as possible. It only looks at the
/// characters surrounding the apostrophe to decide what quote character to use,
/// which means its heuristics aren't perfect. It leans towards assuming that
/// apostrophes are more likely to be used for contractions than paired
/// quotations. So it will do the wrong thing in:
///
///     "He said '1 is the loneliest number.'"
///
/// Here, it guesses that the `'1` is a numeric contraction and produces:
///
///     “He said ’1 is the loneliest number.’”
class ApostropheSyntax extends InlineSyntax {
  ApostropheSyntax() : super(r"'", startCharacter: $apostrophe);

  @override
  bool onMatch(InlineParser parser, Match match) {
    parser.addNode(Text(_quote(parser)));
    return true;
  }

  String _quote(InlineParser parser) {
    var before = -1;
    if (parser.pos > 0) {
      before = parser.charAt(parser.pos - 1);
    }
    var after = -1;
    if (parser.pos < parser.source.length - 1) {
      after = parser.charAt(parser.pos + 1);
    }

    // See if it should be a right quote.
    if (before >= $a && before <= $z) return '’';
    if (before >= $A && before <= $Z) return '’';
    if (before >= $0 && before <= $9) return '’';
    if (before == $dot) return '’';
    if (before == $question) return '’';
    if (before == $exclamation) return '’';
    if (before == $backquote) return '’';

    if (after == $space) return '’';
    if (after == $colon) return '’';
    if (after == $comma) return '’';
    if (after == $dot) return '’';

    // Years like "the '60s".
    if (before == $space && after >= $0 && after <= $9) return '’';

    // Contraction.
    if (after == $s) return '’';

    // See if it should be a left quote.
    if (after >= $a && after <= $z) return '‘';
    if (after >= $A && after <= $Z) return '‘';
    if (after >= $0 && after <= $9) return '‘';

    if (before == $space) return '‘';
    if (before == $lf) return '‘';
    if (before == -1) return '‘';

    // Handle HTML tags. Kind of hacky because we don't want to have to scan
    // all the way back to see if the preceding tag is a closing or opening
    // tag.

    var afterNext = -1;
    if (parser.pos < parser.source.length - 2) {
      afterNext = parser.charAt(parser.pos + 2);
    }

    if (after == $lessThan && afterNext == $slash) return '’';
    if (before == $greaterThan) return '’';

    // If we got here, we couldn't decide, so leave it alone.
    return "'";
  }
}

/// Converts plain '"' double quote characters to left (`“`) and right (`”`)
/// characters as appropriate.
class QuoteSyntax extends InlineSyntax {
  QuoteSyntax() : super(r'"', startCharacter: $double_quote);

  @override
  bool onMatch(InlineParser parser, Match match) {
    parser.addNode(Text(_quote(parser)));
    return true;
  }

  String _quote(InlineParser parser) {
    var before = -1;
    if (parser.pos > 0) {
      before = parser.charAt(parser.pos - 1);
    }
    var after = -1;
    if (parser.pos < parser.source.length - 1) {
      after = parser.charAt(parser.pos + 1);
    }

    // See if it should be a right quote.
    if (before >= $a && before <= $z) return '”';
    if (before >= $A && before <= $Z) return '”';
    if (before >= $0 && before <= $9) return '”';
    if (before == $dot) return '”';
    if (before == $question) return '”';
    if (before == $exclamation) return '”';
    if (before == $backquote) return '”';

    if (after == $space) return '”';
    if (after == $colon) return '”';
    if (after == $comma) return '”';
    if (after == $dot) return '”';

    // See if it should be a left quote.
    if (after >= $a && after <= $z) return '“';
    if (after >= $A && after <= $Z) return '“';
    if (after >= $0 && after <= $9) return '“';

    if (before == $space) return '“';
    if (before == $lf) return '“';
    if (before == -1) return '“';

    // Handle HTML tags.
    var afterNext = -1;
    if (parser.pos < parser.source.length - 2) {
      afterNext = parser.charAt(parser.pos + 2);
    }

    if (after == $lessThan && afterNext == $slash) return '”';
    if (before == $greaterThan) return '”';

    // If we got here, we couldn't decide, so leave it alone.
    return '"';
  }
}
