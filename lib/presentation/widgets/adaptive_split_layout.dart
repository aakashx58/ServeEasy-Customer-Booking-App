import 'package:flutter/material.dart';
import '../../core/constants/app_label.dart';
import '../../core/utils/responsive_utils.dart';

/// Responsive master-detail layout:
/// - On iPhone (`width < 700`), renders [master] full-width.
/// - On iPad (`width >= 700`, both portrait & landscape), renders [master]
///   beside [detail] (or [emptyDetailPlaceholder] when no item is selected).
class AdaptiveSplitLayout extends StatelessWidget {
  const AdaptiveSplitLayout({
    super.key,
    required this.master,
    this.detail,
    this.emptyDetailPlaceholder,
  });

  final Widget master;
  final Widget? detail;
  final Widget? emptyDetailPlaceholder;

  static bool isTablet(BuildContext context) =>
      ResponsiveUtils.isTablet(context);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!ResponsiveUtils.isTabletWidth(constraints.maxWidth)) {
          return master;
        }
        return Row(
          children: [
            SizedBox(
              width: constraints.maxWidth * 0.42,
              child: master,
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: detail ??
                  emptyDetailPlaceholder ??
                  const Center(
                    child: Text(AppLabel.selectItemDetails),
                  ),
            ),
          ],
        );
      },
    );
  }
}
