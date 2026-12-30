import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

/// Loading ignores taps so a second save can't start, and only hides the label
/// so the button keeps its size.
class SaveButton extends StatelessWidget {
  const SaveButton({
    super.key,
    required this.isEnabled,
    required this.onPressed,
    this.isLoading = false,
  });

  final bool isEnabled;

  final VoidCallback onPressed;

  final bool isLoading;

  static const _indicatorSize = 16.0;

  @override
  Widget build(BuildContext context) {
    final looksEnabled = isEnabled || isLoading;
    final textColor = looksEnabled
        ? context.colors.accentStrong
        : context.colors.textDisabled;

    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: looksEnabled
            ? context.colors.primary
            : context.colors.border,
        disabledBackgroundColor: isLoading ? context.colors.primary : null,
        foregroundColor: textColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      onPressed: isEnabled && !isLoading ? onPressed : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Visibility(
            visible: !isLoading,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Text(
              'Save',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
          if (isLoading)
            SizedBox(
              width: _indicatorSize,
              height: _indicatorSize,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: context.colors.accentStrong,
              ),
            ),
        ],
      ),
    );
  }
}
