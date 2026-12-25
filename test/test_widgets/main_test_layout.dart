import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/data/models/local/destination.dart';
import 'package:flavormate/presentation/common/layouts/main_layout.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Duplicate of [MainLayout] but without the GoRouter dependency
class MainTestLayout extends StatefulWidget {
  final Widget child;
  final int activeIndex;

  const MainTestLayout({
    super.key,
    required this.child,
    required this.activeIndex,
  });

  @override
  State<StatefulWidget> createState() => MainTestLayoutState();
}

class MainTestLayoutState extends State<MainTestLayout> {
  bool wideScreen = false;

  final double _drawerWidth = 250;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final double width = MediaQuery.of(context).size.width;
    wideScreen = width - _drawerWidth > 600;
  }

  List<Destination> buildDestinations(BuildContext context) => [
    Destination(
      icon: Symbols.home_rounded,
      label: context.l10n.main_layout__home,
    ),
    Destination(
      icon: Symbols.newsstand_rounded,
      label: context.l10n.main_layout__library,
    ),
    Destination(
      icon: Symbols.shapes_rounded,
      label: context.l10n.main_layout__more,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final destinations = buildDestinations(context);
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: Row(
          children: [
            if (wideScreen)
              M3ENavigationRail(
                background: context.colorScheme.surfaceContainerLow,
                type: .alwaysExpand,
                onDestinationSelected: (_) {},
                selectedIndex: widget.activeIndex,
                sections: [
                  M3ENavigationRailSection(
                    destinations: [
                      for (var destination in destinations)
                        M3ENavigationRailDestination(
                          icon: Icon(destination.icon),
                          selectedIcon: Icon(destination.icon, fill: 1),
                          label: destination.label,
                        ),
                    ],
                  ),
                ],
              ),
            Expanded(child: widget.child),
          ],
        ),
      ),
      bottomNavigationBar: wideScreen
          ? null
          : M3ENavigationBar(
              size: .small,
              selectedIndex: widget.activeIndex,
              destinations: [
                for (var destination in destinations)
                  M3ENavigationBarDestination(
                    label: destination.label,
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.icon, fill: 1),
                  ),
              ],
              onDestinationSelected: (_) {},
            ),
    );
  }
}
