import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/link_form/view/link_form_page.dart';
import 'package:keep_links/features/dashboard/bloc/dashboard_bloc.dart';
import 'package:keep_links/features/dashboard/bloc/dashboard_event.dart';
import 'package:keep_links/features/dashboard/bloc/dashboard_state.dart';
import 'package:keep_links/features/dashboard/view/widgets/link_list_card.dart';
import 'package:keep_links/features/dashboard/view/widgets/link_thumbnail_card.dart';
import 'package:keep_links/features/dashboard/view/widgets/tag_filter_chips.dart';
import 'package:keep_links/features/dashboard/view/widgets/view_mode_toggle.dart';
import 'package:keep_links/features/home/constants/constants.dart';
import 'package:keep_links/features/theme/colors.dart';
import 'package:keep_links/features/theme/theme.dart';
import 'package:keep_links/features/trash/view/trash_page.dart';

/// The Home tab: every saved link, filtered by one tag and a search, in a
/// thumbnail grid or a list.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DashboardBloc(
        urlStoreProvider: GetIt.instance.get<UrlStore>,
        storeChanges: UrlStoreSwitcher.storeChanges,
        previewImageStorage: GetIt.instance.get<PreviewImageStorage>(),
      )..add(const OnInitEvent()),
      child: const DashboardView(),
    );
  }
}

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  /// Size of the floating button. The list leaves room for it, so its last
  /// card can be scrolled clear of the button.
  static const double _fabSize = 56;

  static const double _spacing = 16;

  static const Color _mutedColor = Color(0xFF857B74);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KeepLinksTheme.secondaryLight,
      appBar: _buildAppBar(context),
      floatingActionButton: _buildFab(context),
      body: SafeArea(
        top: false,
        child: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            return switch (state) {
              DashboardLoadingState() => Center(
                child: CircularProgressIndicator(
                  color: KeepLinksColors.appBarTitleColor,
                ),
              ),
              DashboardErrorState() => _buildError(context),
              DashboardSuccessState() => _buildContent(context, state),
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
      title: Text(
        'Keep Links',
        style: TextStyle(
          color: KeepLinksColors.appBarTitleColor,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: 'Trash',
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 24,
              color: KeepLinksColors.appBarTitleColor,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const TrashPage()),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Opens the link form to add a link. A saved link shows up by itself
  /// through the links stream, which also selects "All Items" and clears the
  /// search.
  Widget _buildFab(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: paddingForBottomNavBar),
      child: SizedBox.square(
        dimension: _fabSize,
        child: FloatingActionButton(
          // No hero: the home tabs share one route (IndexedStack), so their
          // FABs would share the default hero tag and crash on navigation.
          heroTag: null,
          tooltip: 'Add link',
          backgroundColor: KeepLinksColors.appBarTitleColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          onPressed: () => _openLinkForm(context),
          child: const Icon(Icons.add_rounded, size: 32),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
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
              context.read<DashboardBloc>().add(const OnInitEvent());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, DashboardSuccessState state) {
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
              paddingForBottomNavBar + _fabSize + kFloatingActionButtonMargin,
            ),
            sliver: switch (state.viewMode) {
              DashboardViewMode.thumbnail => _buildGrid(context, state.urls),
              DashboardViewMode.list => _buildList(context, state.urls),
            },
          ),
      ],
    );
  }

  /// "Your Links", the search bar, and the tag chips with the view toggle.
  Widget _buildHeader(BuildContext context, DashboardSuccessState state) {
    final bloc = context.read<DashboardBloc>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        _buildSearchBar(context),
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
            const SizedBox(width: _spacing),
            ViewModeToggle(
              viewMode: state.viewMode,
              onChanged: (viewMode) => bloc.add(OnViewModeChanged(viewMode)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final bloc = context.read<DashboardBloc>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D2926).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 24, color: _mutedColor),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: bloc.searchController,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: KeepLinksColors.headerTitleColor,
              ),
              onChanged: (_) => bloc.add(const OnSearchQueryChanged()),
              decoration: const InputDecoration(
                hintText: 'Search saved links and titles...',
                hintStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: _mutedColor,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Two cards per row. The card height follows the width, so every image
  /// keeps the preview image shape.
  Widget _buildGrid(BuildContext context, List<Url> urls) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.crossAxisExtent - _spacing) / 2;

        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: _spacing,
            crossAxisSpacing: _spacing,
            mainAxisExtent: LinkThumbnailCard.heightOf(context, cardWidth),
          ),
          itemCount: urls.length,
          itemBuilder: (context, index) {
            final url = urls[index];
            return LinkThumbnailCard(
              url: url,
              imagePath: _imagePathOf(context, url),
              onTap: () => _openLinkForm(context, link: url),
            );
          },
        );
      },
    );
  }

  Widget _buildList(BuildContext context, List<Url> urls) {
    final cardHeight = LinkListCard.heightOf(context);

    return SliverList.separated(
      itemCount: urls.length,
      separatorBuilder: (context, index) => const SizedBox(height: _spacing),
      itemBuilder: (context, index) {
        final url = urls[index];
        return SizedBox(
          height: cardHeight,
          child: LinkListCard(
            url: url,
            imagePath: _imagePathOf(context, url),
            onTap: () => _openLinkForm(context, link: url),
          ),
        );
      },
    );
  }

  /// No saved links at all, or none matching the search. A tag chip only
  /// exists while a saved link has the tag, so a tag alone can't empty the
  /// list: an empty list with no search means nothing is saved yet.
  Widget _buildEmptyMessage(BuildContext context) {
    final searchText = context.read<DashboardBloc>().searchController.text;
    final hasSearch = searchText.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: paddingForBottomNavBar),
      child: Center(
        child: Text(
          hasSearch ? 'No links found' : 'No links saved yet',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: KeepLinksColors.headerSubTitleColor,
          ),
        ),
      ),
    );
  }

  String? _imagePathOf(BuildContext context, Url url) {
    final previewImageName = url.previewImageName;
    if (previewImageName == null) return null;
    return context.read<DashboardBloc>().previewImageStorage.filePathFor(
      previewImageName,
    );
  }

  void _openLinkForm(BuildContext context, {Url? link}) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => LinkFormPage(url: link)));
  }
}
