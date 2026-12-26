import 'package:flutter/material.dart';

/// Text that is read left to right in every language (an address, a host name, a resolver's name), on the side of the
/// page where the language starts. `Text(textDirection: ltr)` alone also moves it to the left edge, away from its title
/// on a right-to-left page; without a direction, a name that is cut off there loses its end but shows "…" at its start.
class LtrText extends StatelessWidget {
  const LtrText(this.text, {super.key, this.style, this.overflow, this.atEnd = false});

  final String text;
  final TextStyle? style;
  final TextOverflow? overflow;

  /// On the side where the language ends, such as a value across from its label.
  final bool atEnd;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Text(
      text,
      textDirection: TextDirection.ltr,
      textAlign: rtl != atEnd ? TextAlign.right : TextAlign.left,
      style: style,
      overflow: overflow,
    );
  }
}
