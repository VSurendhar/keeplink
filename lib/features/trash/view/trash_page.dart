import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/common/widgets/url_search_bar.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:keep_links/features/trash/bloc/trash_bloc.dart';
import 'package:keep_links/features/trash/bloc/trash_event.dart';
import 'package:keep_links/features/trash/bloc/trash_state.dart';
import 'package:keep_links/features/trash/dialog/show_delete_all_links_dialog.dart';
import 'package:keep_links/features/trash/view/widgets/trash_card.dart';
import 'package:keep_links/utils/utils.dart';

/// Lists the trashed links, most recently trashed first. Each one can be
/// restored or permanently deleted.
class TrashPage extends StatelessWidget {
  const TrashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TrashBloc(
        urlStore: GetIt.instance.get<UrlStore>(),
        previewImageStorage: GetIt.instance.get<PreviewImageStorage>(),
      )..add(const OnInitEvent()),
      child: const TrashView(),
    );
  }
}

class TrashView extends StatelessWidget {
  const TrashView({super.key});

  static const double _spacing = 16;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TrashBloc, TrashState>(
      listenWhen: (previous, current) =>
          _actionOf(current) != null &&
          _actionOf(previous) != _actionOf(current),
      listener: (context, state) {
        final action = _actionOf(state);
        if (action == null) return;

        switch (action) {
          case ShowToast():
            Utils.showToast(action.message);
        }

        context.read<TrashBloc>().add(const OnActionHandled());
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: KeepLinksColors.current.background,
          appBar: _buildAppBar(context, state),
          body: SafeArea(
            top: false,
            child: switch (state) {
              TrashLoadingState() => Center(
                child: CircularProgressIndicator(
                  color: KeepLinksColors.current.accent,
                ),
              ),
              TrashErrorState() => _buildError(context),
              TrashSuccessState() => _buildTrash(context, state),
            },
          ),
        );
      },
    );
  }

  /// Actions only exist on [TrashSuccessState].
  static TrashAction? _actionOf(TrashState state) =>
      state is TrashSuccessState ? state.action : null;

  PreferredSizeWidget _buildAppBar(BuildContext context, TrashState state) {
    final hasTrashedUrls =
        state is TrashSuccessState && state.hasAnyTrashedUrls;
    final isProcessing = state is TrashSuccessState && state.isProcessing;

    return AppBar(
      backgroundColor: KeepLinksColors.current.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: IconButton(
          tooltip: 'Back',
          icon: Icon(
            Icons.arrow_back_rounded,
            size: 24,
            color: KeepLinksColors.current.accent,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Text(
        'Trash',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: KeepLinksColors.current.title,
        ),
      ),
      actions: [
        if (isProcessing)
          Padding(
            padding: EdgeInsets.only(right: hasTrashedUrls ? 4 : 16),
            child: Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: KeepLinksColors.current.accent,
                ),
              ),
            ),
          ),
        if (hasTrashedUrls)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PopupMenuButton<TrashMenuAction>(
              tooltip: 'More options',
              enabled: !isProcessing,
              color: KeepLinksColors.current.surface,
              elevation: 0,
              shadowColor: Colors.transparent,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: KeepLinksColors.current.cardBorder),
              ),
              offset: const Offset(0, 40),
              style: const ButtonStyle(
                splashFactory: NoSplash.splashFactory,
                overlayColor: WidgetStatePropertyAll(Colors.transparent),
              ),
              icon: Icon(
                Icons.more_vert_rounded,
                size: 24,
                color: KeepLinksColors.current.accent,
              ),
              onSelected: (action) {
                switch (action) {
                  case TrashMenuAction.restoreAll:
                    context.read<TrashBloc>().add(const OnRestoreAllClicked());
                  case TrashMenuAction.deleteAll:
                    _showDeleteAllConfirmation(context);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<TrashMenuAction>(
                  value: TrashMenuAction.restoreAll,
                  child: Row(
                    children: [
                      Icon(
                        Icons.restore_rounded,
                        size: 20,
                        color: KeepLinksColors.current.accent,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Restore All',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: KeepLinksColors.current.title,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<TrashMenuAction>(
                  value: TrashMenuAction.deleteAll,
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_forever_outlined,
                        size: 20,
                        color: KeepLinksColors.current.danger,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Delete All',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: KeepLinksColors.current.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildError(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Error While Loading Trash',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: KeepLinksColors.current.subtitle,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: KeepLinksColors.current.accent,
            ),
            onPressed: () {
              context.read<TrashBloc>().add(const OnInitEvent());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildTrash(BuildContext context, TrashSuccessState state) {
    final trashedUrls = state.trashedUrls;
    final previewImageStorage = context.read<TrashBloc>().previewImageStorage;
    final cardHeight = TrashCard.heightOf(context);

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(_spacing, 8, _spacing, _spacing),
          sliver: SliverToBoxAdapter(child: _buildSearchBar(context)),
        ),
        if (trashedUrls.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyMessage(context, state),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(_spacing, 0, _spacing, _spacing),
            sliver: SliverList.separated(
              itemCount: trashedUrls.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final trashedUrl = trashedUrls[index];
                final urlId = trashedUrl.url.id;
                final previewImageName = trashedUrl.url.previewImageName;

                return SizedBox(
                  height: cardHeight,
                  child: TrashCard(
                    trashedUrl: trashedUrl,
                    imagePath: previewImageName == null
                        ? null
                        : previewImageStorage.filePathFor(previewImageName),
                    onRestore: () {
                      if (urlId == null || state.isProcessing) return;
                      context.read<TrashBloc>().add(
                        OnRestoreClicked(urlId: urlId),
                      );
                    },
                    onDelete: () {
                      if (urlId == null || state.isProcessing) return;
                      context.read<TrashBloc>().add(
                        OnDeleteClicked(urlId: urlId),
                      );
                    },
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final bloc = context.read<TrashBloc>();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: UrlSearchBar(
        controller: bloc.searchController,
        hintText: 'Search trashed links and titles...',
        onChanged: (_) => bloc.add(const OnSearchQueryChanged()),
      ),
    );
  }

  Widget _buildEmptyMessage(BuildContext context, TrashSuccessState state) {
    final searchText = context.read<TrashBloc>().searchController.text;
    final hasSearch = searchText.trim().isNotEmpty;

    return Center(
      child: Text(
        state.hasAnyTrashedUrls && hasSearch
            ? 'No links found'
            : 'Trash is empty',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: KeepLinksColors.current.subtitle,
        ),
      ),
    );
  }

  Future<void> _showDeleteAllConfirmation(BuildContext context) async {
    final confirmed = await showDeleteAllLinksDialog(context);
    if (confirmed && context.mounted) {
      context.read<TrashBloc>().add(const OnDeleteAllConfirmed());
    }
  }
}
