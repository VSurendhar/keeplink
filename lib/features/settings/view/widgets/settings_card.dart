import 'package:keep_links/features/theme/colors.dart';
import 'package:material_ui/material_ui.dart';

/// The white, outlined surface shared by the cards on the settings page.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.child});

  static const BorderRadius borderRadius = BorderRadius.all(
    Radius.circular(24),
  );

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(
          color: KeepLinksColors.appBarTitleColor.withValues(alpha: 0.2),
        ),
      ),
      child: child,
    );
  }
}
