import 'package:flutter/painting.dart';

double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final l1 = la > lb ? la : lb;
  final l2 = la > lb ? lb : la;
  return (l1 + 0.05) / (l2 + 0.05);
}

enum ContrastWarning { low, inverted }

List<ContrastWarning> contrastWarnings(Color fg, Color bg) {
  final result = <ContrastWarning>[];
  if (contrastRatio(fg, bg) < 4.0) result.add(ContrastWarning.low);
  if (fg.computeLuminance() > bg.computeLuminance()) {
    result.add(ContrastWarning.inverted);
  }
  return result;
}
