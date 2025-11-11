import 'package:flutter/material.dart';

String colorForBaseText(String base) {
  switch (base) {
    case 'A':
      return 'green';
    case 'T':
      return 'blue';
    case 'C':
      return 'orange';
    case 'G':
      return 'red';
    default:
      return 'grey'; // For any other character
  }
}

Color colorForBase(String base) {
  switch (base) {
    case 'A':
      return Colors.green;
    case 'T':
      return Colors.blue;
    case 'C':
      return Colors.orange;
    case 'G':
      return Colors.red;
    case 'U':
      return Colors.blue;
    default:
      return Colors.grey; // For any other character
  }
}

/// Calculates the "Wallace rule" melting temperature (Tm) of a DNA sequence.
/// Algorithm pulled from https://github.com/biopython/biopython/blob/master/Bio/SeqUtils/MeltingTemp.py
double calculateTm(String seq, {bool strict = true}) {
  //double meltingTemp = 2 * (sum(map(seq.count, ("A", "T", "W")))) +
  //    4 * (sum(map(seq.count, ("C", "G", "S"))));
  double meltingTemp = 2 *
          ['A', 'T', 'W']
              .map((b) => seq.split('').where((c) => c == b).length)
              .fold(0, (a, b) => a + b) +
      4 *
          ['C', 'G', 'S']
              .map((b) => seq.split('').where((c) => c == b).length)
              .fold(0, (a, b) => a + b);
  //final tmp = (3 * (sum(map(seq.count, ("K", "M", "N", "R", "Y")))) +
  //    10 / 3.0 * (sum(map(seq.count, ("B", "V")))) +
  //    8 / 3.0 * (sum(map(seq.count, ("D", "H")))));
  final tmp = 3 *
          ["K", "M", "N", "R", "Y"]
              .map((b) => seq.split('').where((c) => c == b).length)
              .fold(0, (a, b) => a + b) +
      10.0 /
          3.0 *
          ["B", "V"]
              .map((b) => seq.split('').where((c) => c == b).length)
              .fold(0, (a, b) => a + b) +
      8.0 /
          3.0 *
          ["D", "H"]
              .map((b) => seq.split('').where((c) => c == b).length)
              .fold(0, (a, b) => a + b);
  if (strict && tmp != 0.0) {
    throw Exception(
        "Ambiguous bases B, D, H, K, M, N, R, V, Y not allowed when strict=true");
  } else {
    meltingTemp += tmp;
  }
  return meltingTemp;
}

Map<String, double> calcPieChart(Iterable<String> sequences) {
  double a = 0;
  double t = 0;
  double g = 0;
  double c = 0;
  double totalBases = 0;
  for (final seq in sequences) {
    final sequence = seq.toUpperCase();
    a += sequence.split('A').length - 1;
    t += sequence.split('T').length - 1;
    g += sequence.split('G').length - 1;
    c += sequence.split('C').length - 1;
    totalBases += sequence.length;
  }
  return {
    'A': a / totalBases * 100,
    'T': t / totalBases * 100,
    'G': g / totalBases * 100,
    'C': c / totalBases * 100,
  };
}

String reverseComplement(String seq, {bool isRNA = false}) {
  final complement = isRNA
      ? {
          'A': 'U',
          'U': 'A',
          'C': 'G',
          'G': 'C',
        }
      : {
          'A': 'T',
          'T': 'A',
          'C': 'G',
          'G': 'C',
        };
  return seq
      .split('')
      .reversed
      .map((base) => complement[base] ?? base)
      .join('');
}
