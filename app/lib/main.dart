import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oligotool/alignment_view.dart';
import 'package:oligotool/api.dart';
import 'package:oligotool/app_options.dart';
import 'package:oligotool/editor_view.dart';
import 'package:oligotool/linking_pcr_page.dart';
import 'package:oligotool/linking_pcr_state.dart';
import 'package:oligotool/root_context.dart';
import 'package:oligotool/ensembl_root_page.dart';
import 'package:oligotool/sequence_browser.dart';
import 'package:oligotool/sequence_database.dart';
import 'package:oligotool/splash.dart';
import 'package:oligotool/storage.dart';
import 'package:oligotool/user/login.dart';
import 'package:oligotool/user/reset_password.dart';
import 'package:oligotool/user/session.dart';
import 'package:oligotool/user/sign_up.dart';
import 'package:oligotool/user/user_credentials.dart';
import 'package:oligotool/util.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:toastification/toastification.dart';
import 'bioutil.dart';

//import 'package:universal_html/html.dart';

final kActiveTabColor = Colors.white.withAlpha(230);
const kInactiveTabColor = Colors.grey;

Future<List<Override>> initGlobalProviders() async {
  final appOptions = await loadAppOptionsBase(secureStorage);
  UserCredentials? creds = await loadUserCredentials(secureStorage);
  if (creds != null) {
    try {
      SequenceDbCache.instance.db = await listSequencesBase(creds);
    } catch (e) {
      if (e is InvalidCredentialsError) {
        print(
            'failed to load sequences on init, retrying with refreshed credentials...');
        try {
          creds = await userRefresh(creds);
          SequenceDbCache.instance.db = await listSequencesBase(creds);
        } catch (e) {
          // Sign out and attempt again after we login.
          try {
            if (creds != null) {
              await signOut(creds);
            }
          } catch (_) {
            // Ignore errors during sign out.
          } finally {
            creds = null;
          }
        }
      }
    }
  }
  EditorState? editorState;
  try {
    editorState = await loadEditorState(secureStorage);
    if (editorState != null) {
      print(
          'Editor state loaded successfully. Undos: ${editorState.undos.length}');
    }
  } catch (e) {
    print('Error loading editor state: $e');
  }
  return [
    editorStateNotifierProvider
        .overrideWith(() => EditorStateNotifier(initialValue: editorState)),
    sessionNotifierProvider.overrideWith(() => SessionNotifier()),
    sequenceDatabaseNotifierProvider.overrideWith(
      () => SequenceDatabaseNotifier(),
    ),
    appOptionsNotifierProvider.overrideWith(
      () => AppOptionsNotifier(initialState: appOptions),
    ),
    userCredentialsNotifierProvider.overrideWith(
      () => UserCredentialsNotifier(initialCredentials: creds),
    ),
  ];
}

List<dynamic> colorizeDNA(String seq) {
  List<dynamic> coloredSeq = [];
  for (int i = 0; i < seq.length; i++) {
    String base = seq[i];
    String color = colorForBaseText(base);
    coloredSeq.add({
      'insert': base,
      'attributes': {
        'color': color,
        'font': kFont,
      },
    });
  }
  coloredSeq.add({'insert': '\n'});
  return coloredSeq;
}

void main() async {
  print('Initializing application...');
  //highlight.registerLanguage('fasta', fasta);
  WidgetsFlutterBinding.ensureInitialized();
  final overrides = await initGlobalProviders();
  runApp(
    ProviderScope(
      overrides: overrides,
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sessionNotifierProvider);
    ref.watch(sessionNotifierProvider.notifier)
      ..widgetRef = ref
      ..context = context;
    return ToastificationWrapper(
      child: MaterialApp(
        title: 'Alignment Analyzer',
        theme: ThemeData(
          fontFamily: kFont,
          brightness: Brightness.dark,
          cardColor: Color.fromARGB(255, 29, 27, 32),
          highlightColor: Colors.white.withAlpha(255),
          splashColor: Colors.white.withAlpha(128),
          hoverColor: Colors.white.withAlpha(64),
        ),
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashPage(),
          '/home': (context) => const MyHomePage(title: 'Alignment Analyzer'),
          '/user/login': (context) => const LoginPage(),
          '/user/resetpassword': (context) => const ResetPasswordPage(),
          '/user/signup': (context) => const SignUpPage(),
        },
      ),
    );
  }
}

class MyHomePage extends ConsumerStatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MyHomePageState();
}

class _MyHomePageState extends ConsumerState<MyHomePage> {
  @override
  void initState() {
    super.initState();
    // Prevent default event handler
    //document.onContextMenu.listen((event) => event.preventDefault());
  }

  Widget _buildBody(BuildContext context) {
    double width = 300;
    switch (currentTab) {
      case 0:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SequenceBrowser(width: width),
            Expanded(child: EditorView()),
          ],
        );
      case 1:
        return EnsemblRootPage();
      //return Row(
      //  crossAxisAlignment: CrossAxisAlignment.stretch,
      //  children: [
      //    SequenceSelector(width: width),
      //    Expanded(child: EditorView()),
      //  ],
      //);
      case 2:
        return AlignmentView(
            textSize: textSize(
                ' ',
                Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontFamily: kFont,
                      fontSize: 14.0,
                    )));
      case 3:
        return LinkingPCRPageScoped();
      default:
        return Center(child: Text('Unknown Tab'));
    }
  }

  Color tabColor(int tabIndex) =>
      currentTab == tabIndex ? kActiveTabColor : kInactiveTabColor;

  int get currentTab =>
      ref.watch(appOptionsNotifierProvider.select((opts) => opts.currentTab));

  Future<void> setCurrentTab(int tabIndex) async {
    await ref.read(appOptionsNotifierProvider.notifier).setCurrentTab(tabIndex);
  }

  Widget _buildSequencesTab(BuildContext context) {
    final bool inactive = currentTab != 0;
    return Tooltip(
      message: 'Sequences',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          AnimatedContainer(
            width: 2,
            height: 50,
            duration: const Duration(milliseconds: 140),
            color: inactive ? Colors.transparent : kActiveTabColor,
          ),
          Expanded(
              child: AspectRatio(
            aspectRatio: 1.0,
            child: Center(
              child: Opacity(
                opacity: inactive ? 0.5 : 1.0,
                child: InkWell(
                  onTap: () => setCurrentTab(0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(children: [
                          Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 140),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .copyWith(
                                        fontFamily: kFont,
                                        height: 0.9,
                                        color: inactive
                                            ? Colors.white
                                            : colorForBase('A'),
                                      ),
                                  child: Text('A'),
                                ),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 140),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .copyWith(
                                        fontFamily: kFont,
                                        height: 0.9,
                                        color: inactive
                                            ? Colors.white
                                            : colorForBase('T'),
                                      ),
                                  child: Text('T'),
                                ),
                              ]),
                          Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 140),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .copyWith(
                                        fontFamily: kFont,
                                        height: 0.9,
                                        color: inactive
                                            ? Colors.white
                                            : colorForBase('G'),
                                      ),
                                  child: Text('G'),
                                ),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 140),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .copyWith(
                                        fontFamily: kFont,
                                        height: 0.9,
                                        color: inactive
                                            ? Colors.white
                                            : colorForBase('C'),
                                      ),
                                  child: Text('C'),
                                ),
                              ]),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildAlignmentTab(BuildContext context) {
    final bool inactive = currentTab != 2;
    return Tooltip(
      message: 'Alignment Analysis',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          AnimatedContainer(
            width: 2,
            height: 50,
            duration: const Duration(milliseconds: 140),
            color: inactive ? Colors.transparent : kActiveTabColor,
          ),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1.0,
              child: Opacity(
                opacity: inactive ? 0.5 : 1.0,
                child: InkWell(
                  onTap: () => setCurrentTab(2),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 140),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .copyWith(
                                      fontFamily: kFont,
                                      fontSize: 10.0,
                                      color: inactive
                                          ? Colors.white
                                          : colorForBase('A'),
                                    ),
                                child: const Text('A'),
                              ),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 140),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .copyWith(
                                      fontFamily: kFont,
                                      fontSize: 10.0,
                                      color: inactive
                                          ? Colors.white
                                          : colorForBase('T'),
                                    ),
                                child: const Text('T'),
                              ),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 140),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .copyWith(
                                      fontFamily: kFont,
                                      fontSize: 10.0,
                                      color: inactive
                                          ? Colors.white
                                          : colorForBase('G'),
                                    ),
                                child: const Text('G'),
                              ),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 140),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge!
                                    .copyWith(
                                      fontFamily: kFont,
                                      fontSize: 10.0,
                                      color: inactive
                                          ? Colors.white
                                          : colorForBase('C'),
                                    ),
                                child: const Text('C'),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(' •||',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge!
                                      .copyWith(
                                        fontFamily: kFont,
                                        fontSize: 10.0,
                                        color: Colors.white.withAlpha(128),
                                      )),
                            ],
                          ),
                        ]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchTab(BuildContext context) {
    final bool inactive = currentTab != 1;
    return Tooltip(
      message: 'Search',
      child: InkWell(
        onTap: () => setCurrentTab(1),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            AnimatedContainer(
              width: 2,
              height: 50,
              duration: const Duration(milliseconds: 140),
              color: inactive ? Colors.transparent : kActiveTabColor,
            ),
            Expanded(
              child: Center(
                child: Opacity(
                  opacity: inactive ? 0.5 : 1.0,
                  child: Center(child: Icon(Icons.search)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkingPCRTab(BuildContext context) {
    final bool inactive = currentTab != 3;
    return Tooltip(
      message: 'Linking PCR Designer',
      child: InkWell(
        onTap: () => setCurrentTab(3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            AnimatedContainer(
              width: 2,
              height: 50,
              duration: const Duration(milliseconds: 140),
              color: inactive ? Colors.transparent : kActiveTabColor,
            ),
            Expanded(
              child: Center(
                child: Opacity(
                  opacity: inactive ? 0.5 : 1.0,
                  child: LinkingPCRIcon(active: !inactive),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.read(sessionNotifierProvider.notifier).context = context;
    return ProviderScope(
      overrides: [
        rootContextProvider.overrideWith(() => RootContext(context: context))
      ],
      child: Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 64,
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSequencesTab(context),
                          _buildSearchTab(context),
                          _buildAlignmentTab(context),
                          _buildLinkingPCRTab(context),
                        ],
                      ),
                      Tooltip(
                        message: 'Logout',
                        child: AspectRatio(
                          aspectRatio: 1.0,
                          child: IconButton(
                            onPressed: () async {
                              await ref
                                  .read(
                                      userCredentialsNotifierProvider.notifier)
                                  .logout();
                              if (!context.mounted) return;
                              Navigator.of(context).popAndPushNamed('/splash');
                            },
                            icon: Icon(Icons.logout),
                          ),
                        ),
                      ),
                    ]),
              ),
            ),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }
}

class LinkingPCRIcon extends StatefulWidget {
  final bool active;

  const LinkingPCRIcon({super.key, required this.active});

  @override
  State<LinkingPCRIcon> createState() => _LinkingPCRIconState();
}

class _LinkingPCRIconState extends State<LinkingPCRIcon> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  color:
                      widget.active ? Colors.red : Colors.white.withAlpha(128),
                  width: 10,
                  height: 1,
                ),
                SizedBox(width: 8),
                Container(
                  color:
                      widget.active ? Colors.red : Colors.white.withAlpha(128),
                  width: 12,
                  height: 1,
                ),
              ],
            ),
            SizedBox(height: 3),
            //Row(
            //  mainAxisAlignment: MainAxisAlignment.start,
            //  children: [
            //    ...'ATGCATGCATGCATG'.split('').map((c) => AnimatedContainer(
            //          duration: const Duration(milliseconds: 140),
            //          color: widget.active ? colorForBase(c) : Colors.white,
            //          width: 2,
            //          height: 2,
            //        )),
            //  ],
            //),
            //SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(width: 7),
                Container(
                  color:
                      widget.active ? Colors.blue : Colors.white.withAlpha(128),
                  width: 15,
                  height: 1,
                ),
              ],
            ),
            SizedBox(height: 3),
            Center(
              child: Row(
                children: [
                  Icon(
                    Icons.link,
                    size: 10.0,
                  ),
                  SizedBox(width: 1),
                  Text('PCR',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontFamily: kFont,
                            fontSize: 9.0,
                            color: widget.active
                                ? Colors.white
                                : Colors.white.withAlpha(128),
                          )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
