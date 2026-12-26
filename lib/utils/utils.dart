import 'package:fluttertoast/fluttertoast.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class Utils {
  static void showToast(
    String msg, {
    double fontSize = 14.0,
    Toast toastLength = Toast.LENGTH_SHORT,
    ToastGravity gravity = ToastGravity.BOTTOM,
  }) {
    Fluttertoast.cancel();
    Fluttertoast.showToast(
      msg: msg,
      backgroundColor: KeepLinksColors.peach.overlay.withValues(alpha: 0.7),
      textColor: KeepLinksColors.peach.onAccent,
      fontSize: fontSize,
      toastLength: toastLength,
      gravity: gravity,
    );
    return;
  }
}
