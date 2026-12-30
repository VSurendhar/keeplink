import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Grows the sheet by the keyboard's height, so the bottom padding that lifts
/// the content doesn't squeeze it into an overflow.
class SheetHeightLimit extends StatelessWidget {
  const SheetHeightLimit({
    super.key,
    this.heightFactor = 0.75,
    required this.child,
  });

  final double heightFactor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    // Bottom sheets remove the top padding from their MediaQuery, so the status
    // bar height is read from the view.
    final statusBarHeight = MediaQueryData.fromView(View.of(context))
        .padding
        .top;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenHeight = constraints.maxHeight;
        final maxHeight = math.min(
          screenHeight * heightFactor + keyboardHeight,
          screenHeight - statusBarHeight,
        );
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: child,
        );
      },
    );
  }
}
