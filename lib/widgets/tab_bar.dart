import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'baby_icon.dart';

class CooTab {
  const CooTab({
    required this.label,
    this.icon,
    this.activeIcon,
    this.baby = false,
  }) : assert(baby || (icon != null && activeIcon != null));
  final String label;
  final IconData? icon;
  final IconData? activeIcon;

  /// Draws Coo's swaddled-baby icon instead of a Material icon.
  final bool baby;
}

/// My Wallet's floating tab bar on the Puffy tiles look: a raised white pill with a highlight that
/// slides to the chosen tab with a little spring. Drag along the bar to move the highlight; let
/// go to open that tab.
class CooTabBar extends StatefulWidget {
  const CooTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  final List<CooTab> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  static const height = 64.0;

  @override
  State<CooTabBar> createState() => _CooTabBarState();
}

class _CooTabBarState extends State<CooTabBar> {
  // While dragging: where the highlight's centre is (in the bar), else null.
  double? _dragX;

  int _indexAt(double x, double itemWidth) =>
      (x / itemWidth).floor().clamp(0, widget.tabs.length - 1);

  @override
  Widget build(BuildContext context) {
    final dark = CooTheme.isDark;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: CooColors.page,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 6, 16, bottom > 0 ? bottom : 12),
        child: Container(
          height: CooTabBar.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: dark
                  ? const [Color(0xFF242B28), Color(0xFF1B211E)]
                  : const [Color(0xFFF6F6F6), Color(0xF2FFFFFF)],
            ),
            border: Border.all(
              color: dark ? const Color(0x1AFFFFFF) : const Color(0xFFE6E6E6),
            ),
            boxShadow: Puffy.shadows(),
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final itemWidth = c.maxWidth / widget.tabs.length;
              final dragging = _dragX != null;
              final pillLeft = dragging
                  ? (_dragX! - itemWidth / 2).clamp(0.0, c.maxWidth - itemWidth)
                  : widget.selected * itemWidth;
              final active = dragging
                  ? _indexAt(_dragX!, itemWidth)
                  : widget.selected;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) =>
                    widget.onSelect(_indexAt(d.localPosition.dx, itemWidth)),
                onHorizontalDragStart: (d) =>
                    setState(() => _dragX = d.localPosition.dx),
                onHorizontalDragUpdate: (d) =>
                    setState(() => _dragX = d.localPosition.dx),
                onHorizontalDragEnd: (_) {
                  final i = _indexAt(_dragX ?? 0, itemWidth);
                  setState(() => _dragX = null);
                  widget.onSelect(i);
                },
                onHorizontalDragCancel: () => setState(() => _dragX = null),
                child: Stack(
                  children: [
                    // The pressed-grey highlight that slides between tabs.
                    AnimatedPositioned(
                      duration: dragging
                          ? Duration.zero
                          : const Duration(milliseconds: 420),
                      curve: Curves.easeOutBack,
                      left: pillLeft + 4,
                      width: itemWidth - 8,
                      top: 4,
                      bottom: 4,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 200),
                        scale: dragging ? 1.06 : 1,
                        child: DecoratedBox(
                          key: const Key('coo-tab-highlight'),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            color: dark
                                ? Colors.black.withValues(alpha: 0.38)
                                : const Color(0xFFE6E6E4),
                            border: Border.all(
                              color: dark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : const Color(0xFFC9C9C7),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < widget.tabs.length; i++)
                          Expanded(
                            child: _TabItem(
                              tab: widget.tabs[i],
                              active: i == active,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({required this.tab, required this.active});
  final CooTab tab;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? CooColors.brand : CooColors.muted;
    return Semantics(
      button: true,
      selected: active,
      label: tab.label,
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            scale: active ? 1.12 : 1,
            child: tab.baby
                ? SwaddledBabyIcon(color: color, size: 22, filled: active)
                : Icon(
                    active ? tab.activeIcon : tab.icon,
                    size: 22,
                    color: color,
                  ),
          ),
          const SizedBox(height: 3),
          Text(
            tab.label,
            maxLines: 1,
            style: CooText.caption.copyWith(
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              color: active ? CooColors.ink : CooColors.muted,
            ),
          ),
          const SizedBox(height: 2),
          // The small green underline under the chosen tab.
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: active ? 18 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: CooColors.brand,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
