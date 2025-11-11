import 'package:flutter/material.dart';
import 'package:oligotool/alignment_view.dart';
import 'package:oligotool/sequence_database.dart';

const kNoSequencesMessage = 'No sequences';

String seqCountMessage(String input) {
  final n = countSequences(input);
  switch (n) {
    case 0:
      return kNoSequencesMessage;
    case 1:
      return '1 sequence';
    default:
      return '$n sequences';
  }
}

class SequenceEditor extends StatefulWidget {
  final String? initialText;

  const SequenceEditor({super.key, this.initialText});

  @override
  State<SequenceEditor> createState() => _SequenceEditorState();
}

class _SequenceEditorState extends State<SequenceEditor> {
  final seqController = TextEditingController();

  String numSeqText = kNoSequencesMessage;

  @override
  void initState() {
    super.initState();
    seqController.text = widget.initialText ?? '';
    numSeqText = seqCountMessage(seqController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            color: Theme.of(context).primaryColorLight.withAlpha(24),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SingleChildScrollView(
                child: TextField(
                  keyboardType: TextInputType.multiline,
                  minLines: 8,
                  maxLines: null,
                  controller: seqController,
                  onChanged: (value) => setState(() {
                    numSeqText = seqCountMessage(value);
                  }),
                  autofocus: true,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: 'Sequence(s)',
                    hintText:
                        'Enter your sequence data here, in raw or FASTA format. Name a sequence by prefixing a line with ">". Organize sequences into folders with "/". Multiple sequences are acceptable. For example:\n\n>seq1\nATGC\n\n>My Project/Gm10234/seq2\nGCTATA\n',
                    border: InputBorder.none,
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontFamily: kFont,
                        fontSize: 16.0,
                      ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              numSeqText,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: kFont,
                    color: Colors.white.withAlpha(128),
                  ),
            ),
            Row(children: [
              Tooltip(
                message: 'Reverses all sequences',
                child: TextButton(
                  style: TextButton.styleFrom(
                      textStyle: Theme.of(context).textTheme.labelLarge),
                  child: const Text('Reverse'),
                  onPressed: () => setState(() {
                    seqController.text = processReverse(seqController.text);
                  }),
                ),
              ),
              Tooltip(
                message: 'Changes all sequences to be their complements',
                child: TextButton(
                  style: TextButton.styleFrom(
                      textStyle: Theme.of(context).textTheme.labelLarge),
                  child: const Text('Complement'),
                  onPressed: () => setState(() {
                    seqController.text = processComplement(seqController.text);
                  }),
                ),
              ),
            ]),
            Row(children: [
              TextButton(
                style: TextButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.labelLarge),
                child: const Text('Confirm'),
                onPressed: () {
                  Navigator.of(context).pop(seqController.text);
                },
              ),
              TextButton(
                style: TextButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.labelLarge),
                child: const Text('Cancel'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ]),
          ],
        ),
      ],
    );
  }
}
