// The app itself runs in this scope
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'dart:async';
import 'dart:convert';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:file_picker_platform_interface/file_picker_platform_interface.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flavormate/core/apis/rest/p_http_client_adapter.dart';
import 'package:flavormate/core/cache/provider/p_cached_image_manager.dart';
import 'package:flavormate/core/mappers/custom_mappers.dart';
import 'package:flavormate/core/navigation/p_go_router.dart';
import 'package:flavormate/core/theme/providers/p_dynamic_color.dart';
import 'package:flavormate/data/models/features/websockets/socket_common_type.dart';
import 'package:flavormate/data/models/features/websockets/socket_common_updates.dart';
import 'package:flavormate/data/repositories/core/user_agent/p_user_agent.dart';
import 'package:flavormate/data/repositories/features/websockets/book/p_socket_book_id.dart';
import 'package:flavormate/data/repositories/features/websockets/common/p_socket_common.dart';
import 'package:flavormate/generated/l10n/l10n.dart';
import 'package:flavormate/main.dart';
import 'package:flavormate/presentation/common/dialogs/f_loading_dialog.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart'
    show FlutterSecureStorage;
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'simulated_server.dart';
import 'ux_checks.dart';

/// A device and its settings.
enum Look {
  phone(Size(390, 844)),
  phoneGermanDark(Size(390, 844), language: 'de', brightness: Brightness.dark),
  smallPhoneLargeText(Size(360, 640), textScale: 1.6),
  tablet(Size(1180, 820));

  final Size size;
  final String language;
  final Brightness brightness;
  final double textScale;

  const Look(
    this.size, {
    this.language = 'en',
    this.brightness = Brightness.light,
    this.textScale = 1,
  });
}

/// Where the app is when a flow starts.
enum StartAt { firstStart, serverChosen, loggedIn }

const _runKnownBugs = bool.fromEnvironment('known_bugs');

/// The mode for screenshots turns off the back button, so flows can't run in it.
const _isScreenshotMode = bool.fromEnvironment('testing_mode');

/// Runs [flow] with the whole app and a [SimulatedServer], once per look.
///
/// Fails if the app throws an error, keeps showing a loading dialog, or sends
/// something the real server doesn't understand.
///
/// A flow that fails because of a mistake in the app that isn't fixed yet gets a
/// [knownBug]. It is skipped unless the tests run with
/// `--dart-define=known_bugs=true`.
void testFlow(
  String name,
  Future<void> Function(FlowApp app) flow, {
  StartAt startAt = StartAt.loggedIn,
  void Function(SimulatedServer server)? prepare,
  List<Look> looks = const [Look.phone],
  String? knownBug,
}) {
  for (final look in looks) {
    final title = [
      name,
      if (looks.length > 1) '(${look.name})',
      if (knownBug != null) '[known bug: $knownBug]',
    ].join(' ');

    testWidgets(
      title,
      skip: _isScreenshotMode || (knownBug != null && !_runKnownBugs),
      (
        tester,
      ) async {
        final server = SimulatedServer();
        prepare?.call(server);

        final app = FlowApp._(
          tester,
          server,
          look,
          FlowReport(name, look.name),
        );
        await app._start(startAt);
        await flow(app);
        await app._finish();
      },
    );
  }
}

/// Call this in `main()` before the first [testFlow].
void setUpFlows() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    MapperContainer.globals.useAll(customMappers);
    EditableText.debugDeterministicCursor = true;
    await _loadFonts();
  });
}

/// Without the real fonts, texts are much wider than in the app.
Future<void> _loadFonts() async {
  final manifest = await rootBundle.loadString('FontManifest.json');
  for (final font in jsonDecode(manifest) as List) {
    final loader = FontLoader(font['family'] as String);
    for (final file in font['fonts'] as List) {
      loader.addFont(rootBundle.load(file['asset'] as String));
    }
    await loader.load();
  }
}

class FlowApp {
  final WidgetTester tester;
  final SimulatedServer server;
  final Look look;
  final FlowReport _report;

  /// The photo that is picked next.
  final photos = _FakeImagePicker();

  /// The files that are picked next.
  final files = _FakeFileSelector();

  /// The dialog for saving a file.
  final savedFiles = _FakeFilePicker();

  /// Texts that were passed on with the share dialog of the device.
  final shared = <String>[];

  /// Addresses that were opened in the browser.
  final openedUrls = <String>[];

  final _boundary = GlobalKey();
  final _updates = StreamController<SocketCommonType>.broadcast();

  FlowApp._(this.tester, this.server, this.look, this._report);

  /// The texts of the app in the language of [look].
  L10n get l10n => lookupL10n(Locale(look.language));

  // ---------------------------------------------------------------------------
  // Start and end

  Future<void> _start(StartAt startAt) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = look.size;
    tester.platformDispatcher
      ..localesTestValue = [Locale(look.language)]
      ..platformBrightnessTestValue = look.brightness
      ..textScaleFactorTestValue = look.textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    debugDisableShadows = false;

    // Otherwise, only the first flow of a file shows where the keyboard is
    M3EFocusInteraction.resetForTest();

    _mockPlatform();
    SharedPreferences.setMockInitialValues({
      if (startAt != StartAt.firstStart) 'CurrentServer': SimulatedServer.url,
    });
    FlutterSecureStorage.setMockInitialValues({
      if (startAt == StartAt.loggedIn) 'JWT': jsonEncode(server.newTokens()),
    });

    await open();
  }

  /// Starts the app. Also restarts it, with everything that is saved on the device.
  Future<void> open() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      RepaintBoundary(
        key: _boundary,
        child: ProviderScope(
          key: UniqueKey(),
          retry: (_, _) => null,
          overrides: [
            pHttpClientAdapterProvider.overrideWithBuild(
              (_, _) =>
                  () => server,
            ),
            // Parts that need a device
            pDynamicColorProvider.overrideWithBuild((_, _) => null),
            pUserAgentProvider.overrideWithBuild((_, _) => 'FlavorMate/Test'),
            pCachedImageManagerProvider.overrideWithBuild((_, _) => null),
            pSocketCommonProvider.overrideWithBuild(
              (_, _) => SocketCommonUpdates.after(_updates.stream),
            ),
            pSocketBookIdProvider.overrideWithBuild(
              (_, _) => const Stream.empty(),
            ),
          ],
          child: const FlavorMateApp(),
        ),
      ),
    );
    await settle();
  }

  /// Sends a live update, as the server does when somebody publishes a recipe.
  Future<void> sendLiveUpdate(
    SocketCommonType update, {
    bool wait = true,
  }) async {
    _updates.add(update);
    if (wait) {
      await settle();
    } else {
      await tester.pump();
    }
  }

  void _mockPlatform() {
    PackageInfo.setMockInitialValues(
      appName: 'FlavorMate',
      packageName: 'de.flavormate',
      version: '7.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    ImagePickerPlatform.instance = photos;
    FileSelectorPlatform.instance = files;
    FilePickerPlatform.instance = savedFiles;

    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.llfbandit.app_links/messages'),
      (_) async => null,
    );
    messenger.setMockStreamHandler(
      const EventChannel('com.llfbandit.app_links/events'),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/share'),
      (call) async {
        shared.add((call.arguments as Map)['text'] as String);
        return 'dev.fluttercommunity.plus/share/dismissed';
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        if (call.method == 'launch') {
          openedUrls.add((call.arguments as Map)['url'] as String);
        }
        return true;
      },
    );
    // Recipes keep the screen on
    messenger.setMockMessageHandler(
      'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi'
      '.toggle',
      (_) async => const StandardMessageCodec().encodeMessage([null]),
    );
  }

  Future<void> _finish() async {
    await settle();
    expectNoLoadingDialog();
    checkErrors();

    // Closing the app must not cause errors either
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    checkErrors();

    debugDisableShadows = true;
    imageCache.clear();
  }

  // ---------------------------------------------------------------------------
  // Checks

  void checkErrors() {
    expect(tester.takeException(), isNull);
    expect(server.problems, isEmpty);
  }

  void expectNoLoadingDialog() {
    expect(
      find.byType(FLoadingDialog),
      findsNothing,
      reason: 'The loading dialog never closed',
    );
  }

  /// Ends a step: checks for errors and adds a picture to the report.
  Future<void> step(String name) async {
    await settle();
    expectNoLoadingDialog();
    checkErrors();
    await picture(name);
  }

  /// Adds a picture to the report without waiting for the server.
  Future<void> picture(String name) => _report.add(
    tester,
    name,
    _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary,
  );

  /// The route on the screen, for example `/recipe-editor`.
  String get location {
    final context = navigationKey.currentContext!;
    final router = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(pGoRouterProvider);
    return router.state.uri.path;
  }

  /// All texts on the screen, to describe problems.
  List<String> get texts => find
      .byType(RichText)
      .onScreen()
      .evaluate()
      .map((it) => (it.widget as RichText).text.toPlainText())
      .where((it) => it.trim().length > 1)
      .toList();

  void sees(Object target) => expect(
    _find(target).onScreen(),
    findsAtLeastNWidgets(1),
    reason: 'On the screen: $texts',
  );

  void seesNot(Object target) => expect(_find(target).onScreen(), findsNothing);

  // ---------------------------------------------------------------------------
  // Actions

  /// Waits until all requests are answered and nothing moves anymore.
  ///
  /// Some pages have a shape that never stops moving. There, this only waits a bit
  /// longer than the app does before it renews a rejected login (one second), so
  /// that messages are still visible afterwards.
  Future<void> settle() async {
    var idle = 0;
    for (var i = 0; i < 80 && idle < 25; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      idle = server.pending == 0 ? idle + 1 : 0;
      if (server.pending == 0 && !tester.binding.hasScheduledFrame) {
        // Answers can start the next request
        await tester.pump(const Duration(milliseconds: 50));
        if (server.pending == 0 && !tester.binding.hasScheduledFrame) return;
      }
      // Pictures are decoded outside of the simulated time
      if (i % 5 == 4) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 2)),
        );
      }
    }
  }

  /// Lets time pass, for example until typed text is saved.
  Future<void> wait([Duration duration = const Duration(seconds: 1)]) async {
    await tester.pump(duration);
    await settle();
  }

  Finder _find(Object target) => switch (target) {
    final String text => find.text(text),
    final IconData icon => find.byIcon(icon),
    final Finder finder => finder,
    _ => throw ArgumentError.value(target),
  };

  /// A button with this text. Titles can have the same text.
  Finder button(String text) => find.ancestor(
    of: find.text(text),
    matching: find.byWidgetPredicate((it) => it is M3EButton),
  );

  Finder field(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byType(TextFormField),
  );

  /// The icon in the same row as a text, for example for deleting it.
  Finder beside(String text, IconData icon) {
    final y = tester.getCenter(find.text(text)).dy;
    double distance(Element it) =>
        ((it.renderObject! as RenderBox).localToGlobal(Offset.zero).dy - y)
            .abs();
    final icons = find.byIcon(icon).evaluate().toList();
    final closest = icons.reduce((a, b) => distance(a) <= distance(b) ? a : b);
    return find.byElementPredicate((it) => it == closest);
  }

  Future<Finder> _show(Object target) async {
    var finder = _find(target);
    if (finder.onScreen().evaluate().isEmpty) {
      if (finder.evaluate().isEmpty) {
        final scrollable = find
            .byWidgetPredicate(
              (it) => it is Scrollable && it.axis == Axis.vertical,
            )
            .onScreen();
        if (scrollable.evaluate().isNotEmpty) {
          for (var i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
            await tester.drag(scrollable.last, const Offset(0, -150));
            await tester.pump(const Duration(milliseconds: 50));
          }
        }
      }
      if (finder.evaluate().isEmpty) {
        fail('"$target" not found. On the screen: $texts');
      }
      // In the middle, bars at the top and bottom don't cover it
      await Scrollable.ensureVisible(finder.evaluate().first, alignment: 0.5);
      await settle();

      // At the end of a page, a message can cover it for a few seconds
      if (finder.onScreen().evaluate().isEmpty &&
          find.byType(SnackBar).evaluate().isNotEmpty) {
        await wait(const Duration(seconds: 5));
      }
    }

    finder = finder.onScreen();
    if (finder.evaluate().isEmpty) {
      fail('"$target" is covered or outside of the screen: $texts');
    }
    return finder.first;
  }

  /// Taps a text, an icon or what a finder finds. Scrolls to it if necessary.
  Future<void> tap(Object target, {bool wait = true}) async {
    await tester.tapAt(tester.getCenter(await _show(target)));
    if (wait) {
      await settle();
    } else {
      await tester.pump();
    }
  }

  /// Like [sees], but scrolls to it if necessary.
  Future<void> finds(Object target) => _show(target);

  Future<void> type(String label, String text) async {
    await tester.enterText(await _show(field(label)), text);
    await tester.pump();
  }

  /// Presses a key on a keyboard.
  Future<void> press(LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await settle();
  }

  /// Whether the keyboard is at [target] or something in it.
  bool hasFocus(Finder target) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null) return false;

    final targets = target.evaluate().toSet();
    var found = targets.contains(focused);
    focused.visitAncestorElements((it) {
      found = found || targets.contains(it);
      return !found;
    });
    return found;
  }

  /// Presses the tab key until the keyboard is at [target].
  Future<void> focus(Finder target) async {
    for (var i = 0; i < 30; i++) {
      await press(LogicalKeyboardKey.tab);
      if (hasFocus(target)) return;
    }
    fail('The keyboard does not reach $target');
  }

  /// Picks [SimulatedServer.photo] from the gallery the next time.
  void preparePhoto() => photos.next = XFile.fromData(
    SimulatedServer.photo,
    name: 'photo.webp',
    mimeType: 'image/webp',
  );

  /// Drags something, for example a row by its handle.
  Future<void> drag(Finder target, Offset distance) async {
    final gesture = await tester.startGesture(
      tester.getCenter(await _show(target)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(distance / 10);
      await tester.pump(const Duration(milliseconds: 20));
    }
    await gesture.up();
    await settle();
  }

  /// The back button in the app bar.
  Future<void> back({bool wait = true}) =>
      tap(find.byType(BackButtonIcon), wait: wait);

  /// Goes back with the gesture or button of the device.
  Future<void> systemBack() async {
    await tester.binding.handlePopRoute();
    await settle();
  }
}

extension on Finder {
  Finder onScreen() => _OnScreenFinder(this);
}

/// Like [Finder.hitTestable], but also accepts what lies below the transparent
/// button of the same tile.
class _OnScreenFinder extends ChainedFinder {
  _OnScreenFinder(super.parent);

  /// Larger stacks are pages or dialogs. With large text, a carousel is 262 high.
  static const _maxTileHeight = 300.0;

  @override
  String get description => 'on the screen: $parent';

  @override
  Iterable<Element> filter(Iterable<Element> parentCandidates) =>
      parentCandidates.where((element) {
        final box = element.renderObject;
        if (box is! RenderBox || !box.hasSize) return false;

        final view = View.of(element);
        final center = box.localToGlobal(box.size.center(Offset.zero));
        final screen =
            Offset.zero & (view.physicalSize / view.devicePixelRatio);
        if (!screen.contains(center)) return false;

        final hit = HitTestResult();
        WidgetsBinding.instance.hitTestInView(hit, center, view.viewId);
        final targets = hit.path.map((it) => it.target).toSet();
        if (targets.contains(box)) return true;

        for (var it = box.parent; it != null; it = it.parent) {
          if (it is RenderStack) {
            return it.size.height < _maxTileHeight && targets.contains(it);
          }
        }
        return false;
      });
}

class _FakeImagePicker extends ImagePickerPlatform {
  /// Null means that the user cancels.
  XFile? next;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async => next;
}

class _FakeFileSelector extends FileSelectorPlatform {
  /// The names. An empty list means that the user cancels.
  List<String> next = const [];

  @override
  Future<List<XFile>> openFiles({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async => [
    for (final name in next)
      // The name is taken from the path on devices
      XFile.fromData(utf8.encode(name), name: name, path: '/files/$name'),
  ];
}

class _FakeFilePicker extends FilePickerPlatform {
  /// The content of the saved files by their name.
  final content = <String, String>{};

  bool cancels = false;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    if (cancels) return null;
    content[fileName] = utf8.decode(bytes);
    return Uri.file('/files/$fileName');
  }
}
