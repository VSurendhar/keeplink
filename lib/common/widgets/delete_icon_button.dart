import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class DeleteIconButton extends StatelessWidget {
  const DeleteIconButton({
    super.key,
    required this.onTap,
    this.padding = const EdgeInsets.all(8),
  });

  final VoidCallback onTap;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: padding,
        child: Icon(
          Icons.delete_outline_rounded,
          size: 20,
          color: context.colors.textDisabled,
        ),
      ),
    );
  }
}
