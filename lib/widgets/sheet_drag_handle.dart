import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

/// Standard 180x5 rounded pill drag handle used across all Taski bottom sheets.
class SheetDragHandle extends StatelessWidget {
  const SheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 180,
        height: 5,
        decoration: BoxDecoration(
          color: AppColors.dragHandle,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}
