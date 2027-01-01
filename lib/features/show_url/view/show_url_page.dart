import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/common/widgets/add_fab.dart';
import 'package:keep_links/common/widgets/url_cards_sliver.dart';
import 'package:keep_links/common/widgets/url_search_bar.dart';
import 'package:keep_links/common/widgets/tag_filter_chips.dart';
import 'package:keep_links/common/widgets/link_sort_button.dart';
import 'package:keep_links/common/widgets/view_mode_toggle.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/link_form/view/link_form_page.dart';
import 'package:keep_links/features/show_url/bloc/show_url_bloc.dart';
import 'package:keep_links/features/show_url/bloc/show_url_event.dart';
import 'package:keep_links/features/show_url/bloc/show_url_state.dart';
import 'package:keep_links/features/theme/colors.dart';
import 'package:keep_links/features/theme/theme.dart';

/// The links of one folder, filtered by one tag and a search, in a thumbnail
/// grid or a list. Opened by tapping a folder.
class ShowUrlPage extends StatelessWidget {
  const ShowUrlPage({
    super.key,
    required this.folderId,
    required this.folderName,
  });

  final int folderId;

  /// Shown as the title.
  final String folderName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ShowUrlBloc(
        folderId: folderId,
        urlStore: GetIt.instance.get<UrlStore>(),
        previewImageStorage: GetIt.instance.get<PreviewImageStorage>(),
      )..add(const OnInitEvent()),
      child: ShowUrlView(folderId: folderId, folderName: folderName),
    );
  }
}

class ShowUrlView extends StatelessWidget {
  const ShowUrlView({
    super.key,
    required this.folderId,
    required this.folderName,
  });

  final int folderId;

  /// Shown as the title.
  final String folderName;

  static const double _spacing = 16;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KeepLinksTheme.secondaryLight,
      appBar: _buildAppBar(context),
      floatingActionButton: AddFab(
        tooltip: 'Add link',
        onPressed: () => _openLinkForm(context),
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<ShowUrlBloc, ShowUrlState>(
          builder: (context, state) {
            return switch (state) {
              ShowUrlLoadingState() => Center(
                child: CircularProgressIndicator(
                  color: KeepLinksColors.appBarTitleColor,
                ),
              ),
              ShowUrlErrorState() => _buildErrorUi(context),
              ShowUrlSuccessState() => _buildContent(context, state),
            };
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: KeepLinksTheme.secondaryLight,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: IconButton(
          tooltip: 'Back',
          style: IconButton.styleFrom(
            backgroundColor: KeepLinksTheme.secondary,
          ),
          icon: Icon(
            Icons.arrow_back_rounded,
            size: 24,
            color: KeepLinksColors.appBarTitleColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Text(
        folderName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: KeepLinksColors.headerTitleColor,
        ),
      ),
    );
  }

  Widget _buildErrorUi(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Error While Loading Links',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: KeepLinksColors.headerSubTitleColor,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: KeepLinksColors.appBarTitleColor,
            ),
            onPressed: () {
              context.read<ShowUrlBloc>().add(const OnInitEvent());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, ShowUrlSuccessState state) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(_spacing, 8, _spacing, _spacing),
          sliver: SliverToBoxAdapter(child: _buildHeader(context, state)),
        ),
        if (state.urls.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyMessage(context),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              _spacing,
              0,
              _spacing,
              AddFab.size + kFloatingActionButtonMargin * 2,
            ),
            sliver: UrlCardsSliver(
              urls: state.urls,
              viewMode: state.viewMode,
              imagePathOf: (url) => _imagePathOf(context, url),
              onTap: (url) => _openLinkForm(context, link: url),
            ),
          ),
      ],
    );
  }

  /// The search bar, then the tag chips with the view toggle.
  Widget _buildHeader(BuildContext context, ShowUrlSuccessState state) {
    final bloc = context.read<ShowUrlBloc>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        UrlSearchBar(
          controller: bloc.searchController,
          onChanged: (_) => bloc.add(const OnSearchQueryChanged()),
        ),
        const SizedBox(height: _spacing),
        Row(
          children: [
            Expanded(
              child: TagFilterChips(
                tags: state.tags,
                selectedTagId: state.selectedTagId,
                onSelected: (tagId) => bloc.add(OnTagClicked(tagId)),
              ),
            ),
            const SizedBox(width: 12),
            LinkSortButton(
              sortOption: state.sortOption,
              onChanged: (sortOption) =>
                  bloc.add(OnSortOptionChanged(sortOption)),
            ),
            const SizedBox(width: 8),
            ViewModeToggle(
              viewMode: state.viewMode,
              onChanged: (viewMode) => bloc.add(OnViewModeChanged(viewMode)),
            ),
          ],
        ),
      ],
    );
  }

  /// The folder has no links, or none match the search. A tag chip only
  /// exists while one of the folder's links has the tag, so a tag alone can't
  /// empty the list.
  Widget _buildEmptyMessage(BuildContext context) {
    final searchText = context.read<ShowUrlBloc>().searchController.text;
    final hasSearch = searchText.trim().isNotEmpty;

    return Center(
      child: Text(
        hasSearch ? 'No links found' : 'No links in this folder',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: KeepLinksColors.headerSubTitleColor,
        ),
      ),
    );
  }

  String? _imagePathOf(BuildContext context, Url url) {
    final previewImageName = url.previewImageName;
    if (previewImageName == null) return null;
    return context.read<ShowUrlBloc>().previewImageStorage.filePathFor(
      previewImageName,
    );
  }

  /// Opens [link] to edit it or move it to the trash, or an empty form for a
  /// new link in this folder. The list updates by itself through the links
  /// stream.
  void _openLinkForm(BuildContext context, {Url? link}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LinkFormPage(url: link, initialFolderId: folderId),
      ),
    );
  }
}
