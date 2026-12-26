import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/common/widgets/sheet_height_limit.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/features/link_form/bottom_sheets/tag_selection_sheet/bloc/tag_selection_bloc.dart';
import 'package:keep_links/features/link_form/bottom_sheets/tag_selection_sheet/bloc/tag_selection_event.dart';
import 'package:keep_links/features/link_form/bottom_sheets/tag_selection_sheet/view/widget/tag_selection_sheet_widget.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

Future<List<Tag>?> showTagSelectionSheet(
  BuildContext context, {
  required List<Tag> selectedTags,
}) {
  return showModalBottomSheet<List<Tag>>(
    context: context,
    backgroundColor: KeepLinksColors.current.surface,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => SheetHeightLimit(
      child: BlocProvider(
        create: (_) => TagSelectionBloc(
          urlStore: GetIt.instance.get<UrlStore>(),
          initialSelectedTags: selectedTags,
        )..add(const OnTagInit()),
        child: const PopScope(
          canPop: false,
          child: AnimatedSize(
            duration: Duration(milliseconds: 250),
            child: TagSelectionSheetWidget(),
          ),
        ),
      ),
    ),
  );
}
