import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/alignment_layout.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/discrete_scroll_controller.dart';
import 'package:oligotool/my_material_scrollbar.dart';
import 'package:sticky_headers/sticky_headers.dart';
import 'package:oligotool/alignment_view.dart';
import 'package:oligotool/bioutil.dart';
import 'package:oligotool/util.dart';
import 'alignment.dart';

class AlignmentAnalysis extends ConsumerStatefulWidget {
  final List<String> inputA;
  final List<String> inputB;
  final AlignmentDirection direction;
  final void Function(
    List<String> inputA,
    List<String> inputB, {
    required AlignmentDirection direction,
    required SortBy sortBy,
    required SortOrder sortOrder,
  }) onTap;
  final void Function(AlignmentLayoutResult) onHoverStart;
  final void Function(AlignmentLayoutResult) onHoverEnd;
  final SortBy sortBy;
  final SortOrder sortOrder;
  final AlignmentSettings settings;
  final DiscreteScrollController scrollController;
  final Size textSize;

  const AlignmentAnalysis({
    super.key,
    required this.inputA,
    required this.inputB,
    required this.onTap,
    required this.onHoverStart,
    required this.onHoverEnd,
    required this.sortBy,
    required this.sortOrder,
    required this.settings,
    required this.scrollController,
    required this.textSize,
    this.direction = AlignmentDirection.both,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _AlignmentAnalysisState();
}

class _AlignmentAnalysisState extends ConsumerState<AlignmentAnalysis> {
  AlignmentLayoutResult? _hoverResult;
  final Set<int> _cursorPosition = {};

  Widget _buildTicks(BuildContext context, Size sz) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: sz.width * 0.5),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final numCols = (constraints.maxWidth / sz.width).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List<Widget>.generate(numCols, (i) {
                  final hover = _cursorPosition.contains(i);
                  return MouseRegion(
                    opaque: false,
                    hitTestBehavior: HitTestBehavior.translucent,
                    onEnter: (_) {
                      setState(() => _cursorPosition
                        ..clear()
                        ..add(i));
                    },
                    onExit: (_) => setState(() => _cursorPosition.remove(i)),
                    child: SizedBox(
                      width: sz.width,
                      child: Center(
                        child: Container(
                          width: 1,
                          color: hover
                              ? Colors.white.withAlpha(64)
                              : Colors.transparent,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.inputA.isEmpty || widget.inputB.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Select input sequences to analyze.',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontSize: 14,
                  fontFamily: kFont,
                ),
          ),
        ),
      );
    }
    final numSections = ref.watch(alignmentNumSectionsProvider(
      widget.inputA,
      widget.inputB,
      direction: widget.direction,
      sortBy: widget.sortBy,
      sortOrder: widget.sortOrder,
      settings: widget.settings,
    ));
    final sz = textSize(
        ' ',
        Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontFamily: kFont,
              fontSize: 14,
            ));
    switch (numSections) {
      case AsyncLoading():
        return const Center(child: CircularProgressIndicator());
      case AsyncError(:final error):
        return Center(child: Text(error.toString()));
      case AsyncData(:final value):
        return Stack(
          children: [
            MouseRegion(
              opaque: false,
              hitTestBehavior: HitTestBehavior.translucent,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 0),
                child: MyMaterialScrollbar(
                  controller: widget.scrollController,
                  onDragStart: () => widget.scrollController.scrolling = true,
                  onDragEnd: () => widget.scrollController.scrolling = false,
                  child: ListView.builder(
                    controller: widget.scrollController,
                    itemCount: value,
                    itemExtentBuilder: (index, dimensions) {
                      if (index < 0 || index >= value) {
                        return null;
                      }
                      final section = ref
                          .watch(alignmentLayoutSectionProvider(
                            widget.inputA,
                            widget.inputB,
                            direction: widget.direction,
                            sortBy: widget.sortBy,
                            sortOrder: widget.sortOrder,
                            settings: widget.settings,
                            index: index,
                          ))
                          .value!;
                      final numResults = section.results.length;
                      final bodyHeight =
                          sz.height * (numResults * 2) + numResults * 4;
                      final headerHeight = sz.height * 2 + 4;
                      return bodyHeight + headerHeight;
                    },
                    itemBuilder: (context, index) {
                      final section = ref
                          .watch(alignmentLayoutSectionProvider(
                            widget.inputA,
                            widget.inputB,
                            direction: widget.direction,
                            sortBy: widget.sortBy,
                            sortOrder: widget.sortOrder,
                            settings: widget.settings,
                            index: index,
                          ))
                          .value!;
                      final initialScrollOffset = section.maxIndent * sz.width;
                      return AlignmentSection(
                        section: section,
                        textSize: sz,
                        hoverResult: _hoverResult,
                        onTap: widget.onTap,
                        direction: widget.direction,
                        sortBy: widget.sortBy,
                        sortOrder: widget.sortOrder,
                        initialScrollOffset: initialScrollOffset,
                        onHoverStart: (result) {
                          widget.onHoverStart(result);
                          setState(() => _hoverResult = result);
                        },
                        onHoverEnd: (result) {
                          widget.onHoverEnd(result);
                          setState(() {
                            if (_hoverResult == result) {
                              _hoverResult = null;
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
            _buildTicks(context, sz),
          ],
        );
      //return Column(
      //  mainAxisAlignment: MainAxisAlignment.start,
      //  crossAxisAlignment: CrossAxisAlignment.start,
      //  children: [
      //    if (forwardAlignments != null)
      //      ...forwardAlignments
      //          .map((result) => result.alignments
      //              .map((id, others) => MapEntry(
      //                  id,
      //                  others
      //                      .map((otherId, a) =>
      //                          MapEntry(otherId, _buildResult(context, a)))
      //                      .values
      //                      .toList()))
      //              .values
      //              .expand((e) => e))
      //          .expand((e) => e),
      //    if (backwardAlignments != null)
      //      ...backwardAlignments
      //          .map((result) => result.alignments
      //              .map((id, others) => MapEntry(
      //                  id,
      //                  others
      //                      .map((otherId, a) => MapEntry(otherId,
      //                          _buildResult(context, a, backward: true)))
      //                      .values
      //                      .toList()))
      //              .values
      //              .expand((e) => e))
      //          .expand((e) => e),
      //  ],
      //);
    }
  }
}

class AlignmentSection extends StatefulWidget {
  final AlignmentLayoutSection section;
  final Size textSize;
  final AlignmentLayoutResult? hoverResult;
  final void Function(
    List<String> inputA,
    List<String> inputB, {
    required AlignmentDirection direction,
    required SortBy sortBy,
    required SortOrder sortOrder,
  }) onTap;
  final void Function(AlignmentLayoutResult) onHoverStart;
  final void Function(AlignmentLayoutResult) onHoverEnd;
  final AlignmentDirection direction;
  final SortBy sortBy;
  final SortOrder sortOrder;
  final double initialScrollOffset;

  const AlignmentSection({
    super.key,
    required this.section,
    required this.textSize,
    required this.hoverResult,
    required this.onTap,
    required this.onHoverStart,
    required this.onHoverEnd,
    required this.direction,
    required this.sortBy,
    required this.sortOrder,
    required this.initialScrollOffset,
  });

  @override
  State<AlignmentSection> createState() => _AlignmentSectionState();
}

class _AlignmentSectionState extends State<AlignmentSection> {
  AlignmentLayoutSection get section => widget.section;
  AlignmentLayoutResult? get hoverResult => widget.hoverResult;
  AlignmentDirection get direction => widget.direction;
  SortBy get sortBy => widget.sortBy;
  SortOrder get sortOrder => widget.sortOrder;

  late DiscreteScrollController _headerScrollController;
  late DiscreteScrollController _horizontalScrollController;
  bool _scrolling = false;

  @override
  void initState() {
    super.initState();
    final initialScrollOffset =
        snap(widget.initialScrollOffset, widget.textSize.width);
    _headerScrollController = DiscreteScrollController(
      stepSize: widget.textSize.width,
      initialScrollOffset: initialScrollOffset,
    )..addListener(_onHeaderScroll);
    _horizontalScrollController = DiscreteScrollController(
      stepSize: widget.textSize.width,
      initialScrollOffset: initialScrollOffset,
    )..addListener(_onHorizontalScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Ensure the initial scroll position is synchronized.
      if (!context.mounted) return;
      _syncScroll(offset: initialScrollOffset);
    });
  }

  @override
  void dispose() {
    _headerScrollController
      ..removeListener(_onHeaderScroll)
      ..dispose();
    _horizontalScrollController
      ..removeListener(_onHorizontalScroll)
      ..dispose();
    super.dispose();
  }

  void _onHeaderScroll() {
    if (_scrolling) return;
    _scrolling = true;
    _horizontalScrollController
        .jumpToNormalized(_headerScrollController.offset);
    _scrolling = false;
  }

  void _onHorizontalScroll() {
    if (_scrolling) return;
    _scrolling = true;
    _headerScrollController
        .jumpToNormalized(_horizontalScrollController.offset);
    _scrolling = false;
  }

  Widget _buildSequence(
    BuildContext context,
    AlignmentLayoutResult? hoverResult,
    String seq,
    int indent,
  ) {
    final textStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontFamily: kFont,
          fontSize: 14,
        );
    final sz = textSize(' ', textStyle);
    return Container(
      color: Colors.black,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: indent * sz.width),
          Text('5\'',
              style: textStyle.copyWith(color: Colors.red.withAlpha(128))),
          Text('-',
              style:
                  textStyle.copyWith(color: textStyle.color!.withAlpha(100))),
          if (hoverResult == null)
            ...seq.split('').map((c) =>
                Text(c, style: textStyle.copyWith(color: colorForBase(c)))),
          if (hoverResult != null)
            ...seq.split('').asMap().entries.map((e) {
              final data = hoverResult.analysis.data;
              final i = e.key -
                  hoverResult.analysis.dataOffset +
                  hoverResult.analysis.a.offset;
              if (i < 0 || i >= data.length) {
                return Text(
                  e.value,
                  style: textStyle.copyWith(color: colorForBase(e.value)),
                );
              }
              Color background = Colors.transparent;
              switch (data[i]) {
                case '|':
                  background = Colors.white.withAlpha(96);
                case '.':
                  background = Colors.white.withAlpha(48);
                  break;
                default:
                  break;
              }
              return Text(
                e.value,
                style: textStyle.copyWith(
                  color: colorForBase(e.value),
                  background: Paint()
                    ..color = background
                    ..style = PaintingStyle.fill,
                ),
              );
            }),
          Text('-',
              style:
                  textStyle.copyWith(color: textStyle.color!.withAlpha(100))),
          Text('3\'',
              style: textStyle.copyWith(color: Colors.blue.withAlpha(128))),
          SizedBox(width: 2 * indent * sz.width),
        ],
      ),
    );
  }

  void _syncScroll({double? offset}) {
    final snapped = snap(
      offset ?? _headerScrollController.offset,
      _headerScrollController.stepSize,
    );
    setState(() {
      _scrolling = true;
      _horizontalScrollController.jumpToNormalized(snapped);
      _headerScrollController.jumpToNormalized(snapped);
      _scrolling = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontFamily: kFont,
          fontSize: 14,
        );
    return StickyHeader(
      header: Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 2),
        child: SizedBox(
          height: widget.textSize.height * 2,
          child: Container(
            color: Colors.black,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: widget.textSize.height,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          '>${section.first.id}',
                          style: textStyle.copyWith(fontSize: 10.0),
                        ),
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  controller: _headerScrollController,
                  scrollDirection: Axis.horizontal,
                  child: _buildSequence(
                    context,
                    hoverResult?.analysis.a.id == section.first.id
                        ? hoverResult
                        : null,
                    hoverResult?.analysis.a.id == section.first.id
                        ? hoverResult!.analysis.a.data
                        : section.first.data,
                    hoverResult?.analysis.a.id == section.first.id
                        ? (section.maxIndent -
                            hoverResult!.offset +
                            hoverResult!.analysis.a.offset)
                        : section.maxIndent + 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _horizontalScrollController,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: section.results.map((result) {
                  return Opacity(
                    opacity: hoverResult == null || hoverResult == result
                        ? 1.0
                        : 0.4,
                    child: _AlignmentResult(
                      first: section.first,
                      second: result.second,
                      sectionMaxIndent: section.maxIndent,
                      result: result,
                      onTap: () => widget.onTap(
                        ['>${section.first.id}'],
                        ['>${result.second.id}'],
                        direction: widget.direction,
                        sortBy: widget.sortBy,
                        sortOrder: widget.sortOrder,
                      ),
                      onMouseEnter: () {
                        widget.onHoverStart(result);
                        _syncScroll();
                      },
                      onMouseExit: () {
                        widget.onHoverEnd(result);
                        _syncScroll();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlignmentResult extends StatefulWidget {
  final Sequence first;
  final Sequence second;
  final int sectionMaxIndent;
  final AlignmentLayoutResult result;
  final void Function() onTap;
  final void Function() onMouseEnter;
  final void Function() onMouseExit;

  const _AlignmentResult({
    required this.first,
    required this.second,
    required this.sectionMaxIndent,
    required this.result,
    required this.onTap,
    required this.onMouseEnter,
    required this.onMouseExit,
  });

  @override
  State<_AlignmentResult> createState() => _AlignmentResultState();
}

class _AlignmentResultState extends State<_AlignmentResult> {
  Sequence get first => widget.first;
  Sequence get second => widget.second;
  AlignmentLayoutResult get result => widget.result;
  bool get forward => widget.result.analysis.forward;

  bool _hover = false;

  List<Widget> _buildPrefix(TextStyle textStyle) {
    final dash = Text('-',
        style: textStyle.copyWith(color: textStyle.color!.withAlpha(100)));
    if (forward) {
      return [
        Text('5\'',
            style: textStyle.copyWith(color: Colors.red.withAlpha(128))),
        dash,
      ];
    }
    return [
      Text('3\'', style: textStyle.copyWith(color: Colors.blue.withAlpha(128))),
      dash,
    ];
  }

  List<Widget> _buildSuffix(TextStyle textStyle) {
    final dash = Text(
      '-',
      style: textStyle.copyWith(color: textStyle.color!.withAlpha(100)),
    );
    if (forward) {
      return [
        dash,
        Text('3\'',
            style: textStyle.copyWith(color: Colors.blue.withAlpha(128))),
      ];
    }
    return [
      dash,
      Text('5\'', style: textStyle.copyWith(color: Colors.red.withAlpha(128))),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontFamily: kFont,
          fontSize: 14,
        );
    final sz = textSize(' ', textStyle);
    final tickColor = Colors.white.withAlpha(_hover ? 255 : 100);
    final analysis = result.analysis;
    return Tooltip(
      message: '>${second.id}'
          '\nIdentity: ${analysis.identity}/${first.data.length}'
          ' (${(analysis.identity.toDouble() / first.data.length.toDouble() * 100).toStringAsPrecision(3)}%)'
          '\nSimilarity: ${analysis.similarity}/${first.data.length}'
          ' (${(analysis.similarity.toDouble() / first.data.length.toDouble() * 100).toStringAsPrecision(3)}%)'
          '\nScore: ${analysis.score}',
      child: MouseRegion(
        opaque: false,
        hitTestBehavior: HitTestBehavior.translucent,
        onEnter: (_) {
          setState(() => _hover = true);
          widget.onMouseEnter();
        },
        onExit: (_) {
          setState(() => _hover = false);
          widget.onMouseExit();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0),
          child: Container(
            color: _hover
                ? Colors.white.withAlpha(48)
                : Colors.black.withAlpha(100),
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: widget.onTap,
              child: Row(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                              width: (widget.sectionMaxIndent -
                                      result.offset +
                                      analysis.dataOffset +
                                      3) *
                                  sz.width),
                          ...analysis.data.split('').map((c) {
                            switch (c) {
                              case ' ':
                                return SizedBox(
                                  width: sz.width,
                                  height: sz.height,
                                );
                              case '|':
                                return SizedBox(
                                  width: sz.width,
                                  height: sz.height,
                                  child: Center(
                                    child: Container(
                                      color: tickColor,
                                      width: 1,
                                      height: sz.height - 4,
                                    ),
                                  ),
                                );
                              case '.':
                                return SizedBox(
                                  width: sz.width,
                                  height: sz.height,
                                  child: Center(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: tickColor,
                                        borderRadius:
                                            BorderRadius.circular(1.5),
                                      ),
                                      width: 3,
                                      height: 3,
                                    ),
                                  ),
                                );
                              default:
                                return Text(
                                  c,
                                  style: textStyle.copyWith(color: tickColor),
                                );
                            }
                          }),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                              width: sz.width *
                                  (widget.sectionMaxIndent -
                                      result.offset +
                                      analysis.b.offset)),
                          ..._buildPrefix(textStyle),
                          ...analysis.b.data.split('').map((c) {
                            var color = colorForBase(c);
                            if (c == '-') {
                              color = color.withAlpha(32);
                            }
                            return Text(c,
                                style: textStyle.copyWith(color: color));
                          }),
                          ..._buildSuffix(textStyle),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(width: (widget.sectionMaxIndent * 3) * sz.width),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OverlapData extends StatelessWidget {
  final String data;

  const OverlapData({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Row(
        children: data.split('').map((c) {
      return SizedBox(
        width: 18.5,
        height: 12,
        child: Center(
          child: c == ' '
              ? Container()
              : c == '|'
                  ? Container(
                      color: Colors.white,
                      width: 1,
                      height: 16,
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(128),
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                      width: 3,
                      height: 3,
                    ),
        ),
      );
    }).toList());
  }
}
