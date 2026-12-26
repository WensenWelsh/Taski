import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'neu_components.dart';

/// Sculpted Neumorphic confirmation dialog for removing a task.
Future<bool> showRemoveTaskConfirmation(BuildContext context) async {
  final bool? result = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x99121B11),
    builder: (BuildContext dialogContext) {
      return const _RemoveTaskDialog();
    },
  );
  return result ?? false;
}

class _RemoveTaskDialog extends StatelessWidget {
  const _RemoveTaskDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: NeuPanel(
        shadowOffset: 8,
        shadowBlur: 18,
        borderRadius: BorderRadius.circular(28),
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Remove this task?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 28 / 22,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Are you sure you want to remove this task? This action cannot be undone.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                height: 23 / 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: NeuStyle.surface,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: NeuStyle.softRaised(offset: 3, blur: 8),
                    ),
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.highPriority,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: NeuStyle.softRaised(offset: 3, blur: 8),
                    ),
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.cardDarkText,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Remove',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
}
