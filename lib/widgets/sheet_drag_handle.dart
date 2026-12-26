import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Frosted pill drag handle used across Taski glass sheets.
class SheetDragHandle extends StatelessWidget {
  const SheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Center(
      child: Container(
        width: 112,
        height: 5,
        decoration: BoxDecoration(
          color: AppColors.dragHandle,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}
