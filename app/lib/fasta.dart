import 'package:highlight/highlight.dart';
import 'package:oligotool/restriction_enzymes.dart';

final fastaTheme = {};

final kMinRestrictionEnzymeLength = 5;

final fasta = Mode(
    refs: {},
    keywords:
        "false synchronized int abstract float private char boolean var static null if const for true while long strictfp finally protected import native final void enum else break transient catch instanceof byte super volatile case assert short package default double public try this switch continue throws protected public private module requires exports do",
    illegal: "<\\/|#",
    contains: [
      Mode(
        className: 'id',
        begin: "^>",
        end: ' |\$',
        relevance: 0,
      ),
      Mode(
        className: "comment",
        begin: "/\\*\\*",
        end: "\\*/",
        relevance: 1,
      ),
      Mode(className: "comment", begin: "//", end: "\$", relevance: 1),
      Mode(className: "comment", begin: "/\\*", end: "\\*/", relevance: 1),
      ...restrictionEnzymes
          .map((e) => e.sites
              .asMap()
              .entries
              .where(
                  (m) => m.value.sequence.length >= kMinRestrictionEnzymeLength)
              .map((m) => Mode(
                    className: '${e.name}-${m.key}',
                    begin: m.value.sequence,
                    relevance: 0,
                  )))
          .expand((e) => e),
      ...'ATGC'.split('').map((base) => Mode(
            className: base,
            begin: base,
            relevance: 1,
          )),
    ]);
