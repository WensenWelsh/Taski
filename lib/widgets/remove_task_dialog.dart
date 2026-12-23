import 'package:material_ui/material_ui.dart';

/// Confirmation overlay matching Figma node 69:504 (Remove Confirmation).
Future<bool> showRemoveTaskConfirmation(BuildContext context) async {
  final bool? result = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x61140F26),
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
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Remove this task?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                height: 28 / 22,
                color: Color(0xFF211D2D),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Are you sure you want to remove this task? This action cannot be undone.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 24 / 16,
                color: Color(0xFF64606F),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: <Widget>[
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFF2F2F7),
                        foregroundColor: const Color(0xFF514B63),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B5E),
                        foregroundColor: const Color(0xFF211D2D),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Remove',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
    );
  }
}
