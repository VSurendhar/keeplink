import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/common/widgets/save_button.dart';
import 'package:keep_links/core/utils/app_defaults.dart';
import 'package:keep_links/features/link_form/bloc/link_form_bloc.dart';
import 'package:keep_links/features/link_form/bloc/link_form_event.dart';
import 'package:keep_links/features/link_form/bloc/link_form_state.dart';
import 'package:keep_links/features/link_form/bottom_sheets/folder_selection_sheet/view/show_folder_selection_sheet.dart';
import 'package:keep_links/features/link_form/bottom_sheets/tag_selection_sheet/view/show_tag_selection_sheet.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/link_form/bottom_sheets/preview_image_source_sheet/view/show_preview_image_source_sheet.dart';
import 'package:keep_links/features/link_form/view/widgets/preview_image_box.dart';
import 'package:keep_links/features/link_form/view/widgets/tag_selection_widget.dart';
import 'package:keep_links/features/home/constants/constants.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:keep_links/utils/utils.dart';

/// Adds a new link, or edits the saved [url] when it is given.
class LinkFormPage extends StatelessWidget {
  const LinkFormPage({
    super.key,
    this.url,
    this.initialUrlString,
    this.initialFolderId,
  });

  final Url? url;

  final String? initialUrlString;

  /// The folder preselected for a new link. A saved link keeps its own folder.
  final int? initialFolderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LinkFormBloc(
        urlStore: GetIt.instance.get<UrlStore>(),
        previewImageStorage: GetIt.instance.get<PreviewImageStorage>(),
        savedUrl: url,
        initialUrlString: initialUrlString,
        initialFolderId: initialFolderId,
      )..add(const OnInitEvent()),
      child: const LinkFormView(),
    );
  }
}

class LinkFormView extends StatelessWidget {
  const LinkFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LinkFormBloc, LinkFormState>(
      listenWhen: (previous, current) =>
          current is LinkFormSuccessState &&
          current.action != null &&
          (previous is! LinkFormSuccessState ||
              previous.action != current.action),
      listener: (context, state) {
        if (state is! LinkFormSuccessState) return;
        final action = state.action;
        if (action == null) return;

        if (action is ShowFolderSelectionSheetAction) {
          _showFolderSelectionSheet(
            context,
            selectedFolder: state.selectedFolder,
          );
        } else if (action is ShowTagSelectionSheetAction) {
          _showTagSelectionSheet(context, selectedTags: state.selectedTags);
        } else if (action is ShowPreviewImageSourceSheetAction) {
          _showPreviewImageSourceSheet(context);
        } else if (action is ShowToast) {
          Utils.showToast(action.message);
        } else if (action is CloseWithMessage) {
          Utils.showToast(action.message);
          Navigator.pop(context);
          return;
        }

        context.read<LinkFormBloc>().add(const OnActionHandled());
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: KeepLinksColors.current.background,
          appBar: _buildAppBar(context, state),
          body: SafeArea(
            child: switch (state) {
              LinkFormLoadingState() => Center(
                child: CircularProgressIndicator(
                  color: KeepLinksColors.current.accent,
                ),
              ),
              LinkFormErrorState() => _buildErrorUi(context),
              LinkFormSuccessState() => _buildSuccessUi(context, state),
            },
          ),
        );
      },
    );
  }

  /// The trash icon and Save are shown only with the form, so nothing can be
  /// saved or trashed while loading or after an error.
  PreferredSizeWidget _buildAppBar(BuildContext context, LinkFormState state) {
    return AppBar(
      backgroundColor: KeepLinksColors.current.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back,
          color: KeepLinksColors.current.title,
          size: 24,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        context.read<LinkFormBloc>().isEditing ? 'Link Details' : 'Add Link',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: KeepLinksColors.current.title,
        ),
      ),
      actions: [
        if (state is LinkFormSuccessState) ...[
          if (state.isEditing)
            IconButton(
              tooltip: 'Move to Trash',
              icon: Icon(
                Icons.delete_outline_rounded,
                color: KeepLinksColors.current.title,
                size: 24,
              ),
              onPressed: state.isMoveToTrashEnabled
                  ? () => context.read<LinkFormBloc>().add(
                      const OnMoveToTrashClicked(),
                    )
                  : null,
            ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: SaveButton(
              isEnabled: state.isSaveEnabled,
              isLoading: state.isSaving,
              onPressed: () {
                context.read<LinkFormBloc>().add(const OnSaveClicked());
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildErrorUi(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Error While Loading Link',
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
              context.read<LinkFormBloc>().add(const OnInitEvent());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessUi(BuildContext context, LinkFormSuccessState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildSectionHeader('Name', isRequired: true),
              const Spacer(),
              Text(
                '${state.urlTitle.characters.length}/${AppDefaults.linkNameMaxLength}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: KeepLinksColors.current.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildNameInputCard(context),
          const SizedBox(height: 16),
          _buildSectionHeader('URL', isRequired: true),
          const SizedBox(height: 12),
          _buildUrlInputCard(context),
          const SizedBox(height: 16),
          _buildPreviewImageBox(
            context,
            previewImageName: state.previewImageName,
            isSaving: state.isSavingPreviewImage,
          ),
          const SizedBox(height: 16),
          _buildSaveToFolderCard(
            context,
            folderName: state.selectedFolder.folderName,
          ),
          const SizedBox(height: 16),
          _buildTagSection(context, tags: state.selectedTags),
          const SizedBox(height: paddingForBottomNavBar),
        ],
      ),
    );
  }

  /// Set [isRequired] to append a red asterisk marking a mandatory field.
  Widget _buildSectionHeader(String title, {bool isRequired = false}) {
    return Text.rich(
      TextSpan(
        text: title,
        children: [
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(color: KeepLinksColors.current.error),
            ),
        ],
      ),
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: KeepLinksColors.current.textDisabled,
      ),
    );
  }

  Widget _buildNameInputCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: KeepLinksColors.current.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: KeepLinksColors.current.shadow.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: context.read<LinkFormBloc>().nameController,
        inputFormatters: [
          LengthLimitingTextInputFormatter(AppDefaults.linkNameMaxLength),
        ],
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.next,
        onSubmitted: (_) {
          context.read<LinkFormBloc>().urlFocusNode.requestFocus();
        },
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: KeepLinksColors.current.title,
        ),
        onChanged: (value) {
          context.read<LinkFormBloc>().add(OnNameChanged(value));
        },
        decoration: InputDecoration(
          hintText: 'Enter the Name',
          hintStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: KeepLinksColors.current.textMuted,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildUrlInputCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: KeepLinksColors.current.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: KeepLinksColors.current.shadow.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.link_rounded,
            color: KeepLinksColors.current.subtitle,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: context.read<LinkFormBloc>().urlController,
              focusNode: context.read<LinkFormBloc>().urlFocusNode,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) {
                context.read<LinkFormBloc>().urlFocusNode.unfocus();
              },
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: KeepLinksColors.current.title,
              ),
              onChanged: (value) {
                context.read<LinkFormBloc>().add(OnUrlChanged(value));
              },
              decoration: InputDecoration(
                hintText: 'Enter link URL',
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: KeepLinksColors.current.textMuted,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: context.read<LinkFormBloc>().urlController,
            builder: (context, value, child) {
              if (value.text.isEmpty) {
                return const SizedBox.shrink();
              }
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      context.read<LinkFormBloc>().urlController.clear();
                      context.read<LinkFormBloc>().urlFocusNode.unfocus();
                      context.read<LinkFormBloc>().add(const OnUrlChanged(''));
                    },
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: KeepLinksColors.current.divider,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close_rounded,
                        size: 12,
                        color: KeepLinksColors.current.subtitle,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// The full path is built here, at display time, from the stored file name.
  Widget _buildPreviewImageBox(
    BuildContext context, {
    required String? previewImageName,
    required bool isSaving,
  }) {
    final bloc = context.read<LinkFormBloc>();
    final imagePath = previewImageName == null
        ? null
        : bloc.previewImageStorage.filePathFor(previewImageName);
    return PreviewImageBox(
      imagePath: imagePath,
      isSaving: isSaving,
      onTap: () => bloc.add(const OnShowPreviewImageSourceSheetRequested()),
    );
  }

  Widget _buildSaveToFolderCard(
    BuildContext context, {
    required String folderName,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Save To', isRequired: true),
        const SizedBox(height: 12),
        Material(
          color: KeepLinksColors.current.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: () {
              context.read<LinkFormBloc>().add(
                const OnShowFolderSheetRequested(),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: KeepLinksColors.current.shadow.withValues(
                      alpha: 0.04,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: KeepLinksColors.current.selectedFill,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.folder_outlined,
                      color: KeepLinksColors.current.subtitle,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      folderName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: KeepLinksColors.current.textStrong,
                      ),
                    ),
                  ),
                  Icon(
                    Symbols.unfold_more,
                    color: KeepLinksColors.current.iconFaint,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTagSection(BuildContext context, {required List<Tag> tags}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Tags'),
        const SizedBox(height: 12),
        TagSelectionWidget(
          tags: tags,
          onRemoveTag: (tag) {
            context.read<LinkFormBloc>().add(OnTagRemoved(tag));
          },
          onAddTagTap: () {
            context.read<LinkFormBloc>().add(const OnShowTagSheetRequested());
          },
        ),
      ],
    );
  }

  Future<void> _showFolderSelectionSheet(
    BuildContext context, {
    required Folder selectedFolder,
  }) async {
    final folder = await showFolderSelectionSheet(
      context,
      selectedFolder: selectedFolder,
    );
    if (folder != null && context.mounted) {
      context.read<LinkFormBloc>().add(OnFolderSelected(folder: folder));
    }
  }

  Future<void> _showTagSelectionSheet(
    BuildContext context, {
    required List<Tag> selectedTags,
  }) async {
    final tags = await showTagSelectionSheet(
      context,
      selectedTags: selectedTags,
    );
    if (tags != null && context.mounted) {
      context.read<LinkFormBloc>().add(OnTagsSelected(tags));
    }
  }

  Future<void> _showPreviewImageSourceSheet(BuildContext context) async {
    final source = await showPreviewImageSourceSheet(context);
    if (source != null && context.mounted) {
      context.read<LinkFormBloc>().add(OnPickPreviewImageRequested(source));
    }
  }
}
