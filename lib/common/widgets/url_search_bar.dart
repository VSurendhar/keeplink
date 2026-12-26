import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

/// The white, rounded search box above a list of links. The screen's BLoC
/// owns [controller], so it can clear the text.
class UrlSearchBar extends StatelessWidget {
  const UrlSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search saved links and titles...',
  });

  final TextEditingController controller;

  /// Called with the new text on every keystroke.
  final ValueChanged<String> onChanged;

  final String hintText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: KeepLinksColors.current.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: KeepLinksColors.current.shadow.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 24,
            color: KeepLinksColors.current.textMuted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: KeepLinksColors.current.title,
              ),
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: KeepLinksColors.current.textMuted,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
