import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/common/widgets/url_search_bar.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/theme/colors.dart';
import 'package:keep_links/features/theme/theme.dart';
import 'package:keep_links/features/trash/bloc/trash_bloc.dart';
import 'package:keep_links/features/trash/bloc/trash_event.dart';
import 'package:keep_links/features/trash/bloc/trash_state.dart';
import 'package:keep_links/features/trash/view/widgets/trash_card.dart';
import 'package:keep_links/features/trash/view/widgets/trash_confirmation_dialog.dart';
import 'package:keep_links/utils/utils.dart';

/// Lists the trashed links, most recently trashed first. Each one can be
/// restored or permanently deleted, and the whole trash can be emptied.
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
          backgroundColor: KeepLinksTheme.secondaryLight,
          appBar: _buildAppBar(context, state),
          body: SafeArea(
            top: false,
            child: switch (state) {
              TrashLoadingState() => Center(
                child: CircularProgressIndicator(
                  color: KeepLinksColors.appBarTitleColor,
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

    return AppBar(
      backgroundColor: KeepLinksTheme.secondaryLight,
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
            color: KeepLinksColors.appBarTitleColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Text(
        'Trash',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: KeepLinksColors.headerTitleColor,
        ),
      ),
      actions: [
        if (hasTrashedUrls)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Empty Trash',
              icon: Icon(
                Icons.delete_sweep_outlined,
                size: 24,
                color: KeepLinksColors.appBarTitleColor,
              ),
              onPressed: () => _showEmptyTrashConfirmation(context),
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
              color: KeepLinksColors.headerSubTitleColor,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: KeepLinksColors.appBarTitleColor,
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
            child: _buildEmptyMessage(context),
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
                      if (urlId == null) return;
                      context.read<TrashBloc>().add(
                        OnRestoreClicked(urlId: urlId),
                      );
                    },
                    onDelete: () {
                      if (urlId == null) return;
                      _showDeleteConfirmation(context, urlId);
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

  Widget _buildEmptyMessage(BuildContext context) {
    final searchText = context.read<TrashBloc>().searchController.text;
    final hasSearch = searchText.trim().isNotEmpty;

    return Center(
      child: Text(
        hasSearch ? 'No links found' : 'Trash is empty',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: KeepLinksColors.headerSubTitleColor,
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int urlId) {
    showDialog<void>(
      context: context,
      builder: (_) => TrashConfirmationDialog(
        title: 'Delete Link',
        message: 'Delete this link permanently? This action cannot be undone.',
        confirmLabel: 'Delete',
        onConfirm: () {
          context.read<TrashBloc>().add(OnDeleteConfirmed(urlId: urlId));
        },
      ),
    );
  }

  void _showEmptyTrashConfirmation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => TrashConfirmationDialog(
        title: 'Empty Trash',
        message:
            'Delete everything in the trash permanently? This action cannot be undone.',
        confirmLabel: 'Empty',
        onConfirm: () {
          context.read<TrashBloc>().add(const OnEmptyTrashConfirmed());
        },
      ),
    );
  }
}
