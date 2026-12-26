import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keep_links/common/widgets/delete_icon_button.dart';
import 'package:keep_links/common/widgets/sheet_drag_handle.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/features/link_form/bottom_sheets/folder_selection_sheet/bloc/folder_selection_bloc.dart';
import 'package:keep_links/features/link_form/bottom_sheets/folder_selection_sheet/bloc/folder_selection_event.dart';
import 'package:keep_links/features/link_form/bottom_sheets/folder_selection_sheet/bloc/folder_selection_state.dart';
import 'package:keep_links/utils/utils.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class FolderSelectionSheetWidget extends StatelessWidget {
  const FolderSelectionSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FolderSelectionBloc, FolderSelectionState>(
      listenWhen: (previous, current) =>
          current.action != null && previous.action != current.action,
      listener: (context, state) {
        final action = state.action;
        if (action == null) return;

        if (action is ShowToast) {
          Utils.showToast(action.message);
        } else if (action is CloseWithSelectedFolder) {
          final message = action.message;
          if (message != null) {
            Utils.showToast(message);
          }
          Navigator.pop(context, action.folder);
        }

        context.read<FolderSelectionBloc>().add(const OnActionHandled());
      },
      builder: (context, state) {
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SheetDragHandle(),
                    const SizedBox(height: 16),
                    _buildHeader(),
                    const SizedBox(height: 16),
                    _buildCreateNewFolderRow(context, state),
                    const SizedBox(height: 12),
                    Flexible(
                      child: state.isLoading
                          ? const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 16,
                              ),
                              child: Center(
                                heightFactor: 1.0,
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : _buildFolderList(context, state),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Text(
      'Save to Folder',
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: KeepLinksColors.current.title,
      ),
    );
  }

  Widget _buildCreateNewFolderRow(
    BuildContext context,
    FolderSelectionState state,
  ) {
    final bloc = context.read<FolderSelectionBloc>();

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: KeepLinksColors.current.border, width: 1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            bloc.add(const OnToggleCreateMode());
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: KeepLinksColors.current.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.create_new_folder_outlined,
                    color: KeepLinksColors.current.accentStrong,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create New Folder',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: KeepLinksColors.current.title,
                        ),
                      ),
                      if (state.isCreating) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 38,
                                decoration: BoxDecoration(
                                  color: KeepLinksColors.current.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: KeepLinksColors.current.border,
                                    width: 1,
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                alignment: Alignment.centerLeft,
                                child: TextField(
                                  controller: bloc.createFolderController,
                                  focusNode: bloc.createFolderFocusNode,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: KeepLinksColors.current.textStrong,
                                  ),
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) {
                                    bloc.createFolderFocusNode.unfocus();
                                    bloc.add(const OnSaveFolderClicked());
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Enter folder name...',
                                    hintStyle: TextStyle(
                                      fontSize: 14,
                                      color:
                                          KeepLinksColors.current.textDisabled,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: KeepLinksColors.current.accentStrong,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  bloc.createFolderFocusNode.unfocus();
                                  bloc.add(const OnSaveFolderClicked());
                                },
                                child: Container(
                                  height: 38,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Save',
                                    style: TextStyle(
                                      color: KeepLinksColors.current.onAccent,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFolderList(BuildContext context, FolderSelectionState state) {
    if (state.folders.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          heightFactor: 1.0,
          child: Text(
            'No folders found',
            style: TextStyle(
              fontSize: 14,
              color: KeepLinksColors.current.textDisabled,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: state.folders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        return _buildFolderItem(
          context: context,
          item: state.folders[index],
          selectedFolder: state.selectedFolder,
        );
      },
    );
  }

  Widget _buildFolderItem({
    required BuildContext context,
    required FolderItem item,
    required Folder selectedFolder,
  }) {
    final folder = item.folder;
    final isSelected =
        selectedFolder.folderName == folder.folderName &&
        selectedFolder.id == folder.id;

    return Material(
      color: isSelected
          ? KeepLinksColors.current.selectedFill
          : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          context.read<FolderSelectionBloc>().createFolderFocusNode.unfocus();
          Navigator.pop(context, folder);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isSelected
                      ? KeepLinksColors.current.selectedIconFill
                      : KeepLinksColors.current.placeholderFill,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isSelected ? Icons.folder_rounded : Icons.folder_outlined,
                  size: 20,
                  color: isSelected
                      ? KeepLinksColors.current.accentStrong
                      : KeepLinksColors.current.textDisabled,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      folder.folderName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: KeepLinksColors.current.title,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.linkCount} links',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: KeepLinksColors.current.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (!context.read<FolderSelectionBloc>().isDefaultFolder(folder))
                _buildDeleteButton(context, folder),
              const SizedBox(width: 8),
              _buildSelectionIndicator(isSelected),
            ],
          ),
        ),
      ),
    );
  }

  /// Deletes [folder] on tap; its links move to the default folder.
  Widget _buildDeleteButton(BuildContext context, Folder folder) {
    return DeleteIconButton(
      onTap: () {
        context.read<FolderSelectionBloc>().add(OnDeleteFolderClicked(folder));
      },
    );
  }

  Widget _buildSelectionIndicator(bool isSelected) {
    if (isSelected) {
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: KeepLinksColors.current.accentStrong,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.check_rounded,
          color: KeepLinksColors.current.onAccent,
          size: 12,
        ),
      );
    }
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: KeepLinksColors.current.placeholderFill,
        shape: BoxShape.circle,
      ),
    );
  }
}
