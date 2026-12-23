import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Something that works, but may feel off.
class Finding {
  final String kind;
  final String detail;

  const Finding(this.kind, this.detail);

  @override
  bool operator ==(Object other) =>
      other is Finding && other.kind == kind && other.detail == detail;

  @override
  int get hashCode => Object.hash(kind, detail);

  @override
  String toString() => '$kind: $detail';
}

/// Looks for small touch targets, buttons without a name and cut-off texts.
///
/// These are only findings and don't let a test fail, because not all of them are
/// mistakes.
List<Finding> findUxIssues(WidgetTester tester) => [
  ..._checkSemantics(tester),
  ..._checkTexts(tester),
];

/// Material recommends at least 48 × 48.
const _minTarget = 48.0;

List<Finding> _checkSemantics(WidgetTester tester) {
  final view = tester.binding.renderViews.first;
  final root = view.owner?.semanticsOwner?.rootSemanticsNode;
  if (root == null) return const [];

  final ratio = tester.view.devicePixelRatio;
  final screen = Offset.zero & (tester.view.physicalSize / ratio);
  final findings = <Finding>[];

  void visit(SemanticsNode node, Matrix4 parent) {
    final transform = node.transform == null
        ? parent
        : (parent.clone()..multiply(node.transform!));
    final data = node.getSemanticsData();

    if (data.flagsCollection.isHidden) return;

    if (data.hasAction(SemanticsAction.tap)) {
      final physical = MatrixUtils.transformRect(transform, node.rect);
      final rect = Rect.fromLTRB(
        physical.left / ratio,
        physical.top / ratio,
        physical.right / ratio,
        physical.bottom / ratio,
      );
      final name = [
        data.label,
        data.tooltip,
        data.value,
        data.hint,
      ].where((it) => it.trim().isNotEmpty).join(', ').replaceAll('\n', ' ');
      final place = '(${rect.center.dx.round()}, ${rect.center.dy.round()})';

      if (name.isEmpty) {
        findings.add(Finding('Button without a name', 'at $place'));
      }

      // Partly scrolled out of view is not too small
      final isInside =
          screen.deflate(1).expandToInclude(rect) == screen.deflate(1);
      if (isInside &&
          (rect.width < _minTarget - 0.5 || rect.height < _minTarget - 0.5)) {
        final size = '${rect.width.round()}×${rect.height.round()}';
        findings.add(
          Finding('Small touch target', '$size, "$name" at $place'),
        );
      }
    }

    // For screen readers, merged nodes are a single one
    if (node.mergeAllDescendantsIntoThisNode) return;

    node.visitChildren((child) {
      visit(child, transform);
      return true;
    });
  }

  visit(root, Matrix4.identity());
  return findings;
}

List<Finding> _checkTexts(WidgetTester tester) {
  final findings = <Finding>[];

  for (final element in find.byType(RichText).hitTestable().evaluate()) {
    final paragraph = element.renderObject;
    if (paragraph is! RenderParagraph || !paragraph.hasSize) continue;
    final text = paragraph.text.toPlainText(includePlaceholders: false);

    if (paragraph.didExceedMaxLines) {
      findings.add(Finding('Cut-off text', '"$text"'));
    }
    if (RegExp(r"\bnull\b|Instance of '|\{\w+\}").hasMatch(text)) {
      findings.add(Finding('Technical text', '"$text"'));
    }
  }

  return findings;
}

/// Writes pictures and findings to `build/flow_report` if the tests run with
/// `--dart-define=flow_report=true`.
class FlowReport {
  static const enabled = bool.fromEnvironment('flow_report');
  static const _root = 'build/flow_report';

  final Directory _directory;
  final _known = <Finding>{};

  /// Found since the last step.
  final pending = <Finding>[];

  int _steps = 0;

  FlowReport(String flow, String look)
    : _directory = Directory('$_root/${_clean(flow)}/${_clean(look)}') {
    if (!enabled) return;
    if (_directory.existsSync()) _directory.deleteSync(recursive: true);
    _directory.createSync(recursive: true);
  }

  static String _clean(String name) =>
      name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_');

  Future<void> add(
    WidgetTester tester,
    String step,
    RenderRepaintBoundary boundary,
  ) async {
    if (!enabled) return;

    final number = '${++_steps}'.padLeft(2, '0');
    final findings = [
      ...pending,
      ...findUxIssues(tester),
    ].where(_known.add).toList();
    pending.clear();
    if (findings.isNotEmpty) {
      File('${_directory.path}/findings.txt').writeAsStringSync(
        ['$number $step', ...findings.map((it) => '   $it'), ''].join('\n'),
        mode: FileMode.append,
      );
    }

    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      File(
        '${_directory.path}/${number}_${_clean(step)}.png',
      ).writeAsBytesSync(png!.buffer.asUint8List());
    });
  }
}
