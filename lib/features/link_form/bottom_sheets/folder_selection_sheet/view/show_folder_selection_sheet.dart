import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/common/widgets/sheet_height_limit.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/features/link_form/bottom_sheets/folder_selection_sheet/bloc/folder_selection_bloc.dart';
import 'package:keep_links/features/link_form/bottom_sheets/folder_selection_sheet/bloc/folder_selection_event.dart';
import 'package:keep_links/features/link_form/bottom_sheets/folder_selection_sheet/view/widget/folder_selection_sheet_widget.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

Future<Folder?> showFolderSelectionSheet(
  BuildContext context, {
  required Folder selectedFolder,
}) {
  return showModalBottomSheet<Folder>(
    context: context,
    backgroundColor: KeepLinksColors.current.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => SheetHeightLimit(
      child: BlocProvider(
        create: (_) => FolderSelectionBloc(
          urlStore: GetIt.instance.get<UrlStore>(),
          initialSelectedFolder: selectedFolder,
        )..add(const OnInitEvent()),
        child: const AnimatedSize(
          duration: Duration(milliseconds: 250),
          child: FolderSelectionSheetWidget(),
        ),
      ),
    ),
  );
}
