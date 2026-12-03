import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/utils/responsive_utils.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class DockNavItem {
  const DockNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// iOS-style frosted floating dock navigation bar with tonal border separation
/// (no drop shadows).
class FloatingDockNav extends StatelessWidget {
  const FloatingDockNav({
    super.key,
    required this.selectedIndex,
    required this.items,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<DockNavItem> items;
  final ValueChanged<int> onSelected;

  /// Bottom clearance needed so scrollable content and overlays clear the dock
  /// on phones while using standard spacing on iPad (`NavigationRail`).
  static double bottomClearance(BuildContext context) {
    if (ResponsiveUtils.isTablet(context)) return 20;
    return MediaQuery.paddingOf(context).bottom + 96;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: 0.6),
                  width: 1,
                ),
              ),
              child: Row(
                children: List.generate(items.length, (index) {
                  final item = items[index];
                  final selected = index == selectedIndex;
                  return Expanded(
                    child: Semantics(
                      label: item.label,
                      selected: selected,
                      button: true,
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXl),
                        onTap: () => onSelected(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? theme.colorScheme.primary
                                    .withValues(alpha: 0.14)
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusXl),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                selected ? item.selectedIcon : item.icon,
                                size: 22,
                                color: selected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.label,
                                style: AppTypography.labelSmall(context)
                                    .copyWith(
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
