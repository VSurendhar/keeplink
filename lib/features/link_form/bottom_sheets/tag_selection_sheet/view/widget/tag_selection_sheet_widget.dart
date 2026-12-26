import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keep_links/common/widgets/delete_icon_button.dart';
import 'package:keep_links/common/widgets/sheet_drag_handle.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/features/link_form/bottom_sheets/tag_selection_sheet/bloc/tag_selection_bloc.dart';
import 'package:keep_links/features/link_form/bottom_sheets/tag_selection_sheet/bloc/tag_selection_event.dart';
import 'package:keep_links/features/link_form/bottom_sheets/tag_selection_sheet/bloc/tag_selection_state.dart';
import 'package:keep_links/utils/utils.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class TagSelectionSheetWidget extends StatelessWidget {
  const TagSelectionSheetWidget({super.key});

  static const double _tagNameFontSize = 14;
  static const double _linkCountFontSize = 12;
  static const double _tagTextLineHeight = 1.5;
  static const double _tagTextGap = 2;

  /// Height of a tag card at the current text size: its vertical padding
  /// (8 + 8) and border (1 + 1), around the taller of the two texts and the
  /// delete button (4 + 20 + 4).
  ///
  /// Each text's height is rounded up to a whole pixel, as Flutter does when
  /// it lays out text. A fixed width-to-height ratio ignored the text size,
  /// so the texts overflowed at some sizes.
  static double _tagItemHeightOf(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final nameHeight = (textScaler.scale(_tagNameFontSize) * _tagTextLineHeight)
        .ceilToDouble();
    final countHeight =
        (textScaler.scale(_linkCountFontSize) * _tagTextLineHeight)
            .ceilToDouble();
    final textsHeight = nameHeight + _tagTextGap + countHeight;
    const deleteButtonHeight = 28.0;
    const paddingAndBorder = 18.0;
    return paddingAndBorder + math.max(textsHeight, deleteButtonHeight);
  }

  bool _isTagSelected(List<Tag> selectedTags, Tag tag) {
    return selectedTags.any((t) => t.tagName == tag.tagName && t.id == tag.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TagSelectionBloc, TagSelectionState>(
      listenWhen: (previous, current) =>
          current.action != null && previous.action != current.action,
      listener: (context, state) {
        final action = state.action;
        if (action == null) return;

        if (action is ShowToast) {
          Utils.showToast(action.message);
        }

        context.read<TagSelectionBloc>().add(const OnActionHandled());
      },
      builder: (context, state) {
        final selectedTags = state.selectedTags;
        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          // Lift the content above the keyboard; isScrollControlled sheets
          // don't do this on their own.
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
                    _buildHeader(context, selectedTags),
                    const SizedBox(height: 16),
                    _buildCreateNewTagRow(context, state),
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
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLibraryHeader(state.totalTagCount),
                                const SizedBox(height: 8),
                                _buildTagGrid(context, state),
                                const SizedBox(height: 16),
                                _buildApplyButton(context, selectedTags),
                              ],
                            ),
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

  Widget _buildHeader(BuildContext context, List<Tag> selectedTags) {
    final selectedCount = selectedTags.length;

    return Row(
      children: [
        Text(
          'Select Tags',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: KeepLinksColors.current.title,
          ),
        ),
        if (selectedCount > 0) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: KeepLinksColors.current.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '$selectedCount Selected',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: KeepLinksColors.current.accentStrong,
              ),
            ),
          ),
        ],
        const Spacer(),
        if (selectedCount > 0)
          GestureDetector(
            onTap: () {
              context.read<TagSelectionBloc>().createTagFocusNode.unfocus();
              context.read<TagSelectionBloc>().add(const OnClearAllRequested());
            },
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text(
                'Clear',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: KeepLinksColors.current.textMuted,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCreateNewTagRow(BuildContext context, TagSelectionState state) {
    final bloc = context.read<TagSelectionBloc>();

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
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.add_rounded,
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
                        'Create New Tag',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: KeepLinksColors.current.title,
                        ),
                      ),
                      if (state.isCreating) ...[
                        const SizedBox(height: 10),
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
                                  controller: bloc.createTagController,
                                  focusNode: bloc.createTagFocusNode,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: KeepLinksColors.current.title,
                                  ),
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) {
                                    bloc.createTagFocusNode.unfocus();
                                    bloc.add(const OnSaveTagClicked());
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Enter tag name...',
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
                                  bloc.createTagFocusNode.unfocus();
                                  bloc.add(const OnSaveTagClicked());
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

  Widget _buildLibraryHeader(int totalTagCount) {
    return Row(
      children: [
        Text(
          'Available Tags',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: KeepLinksColors.current.textDisabled,
          ),
        ),
        const Spacer(),
        Text(
          '$totalTagCount Tags',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: KeepLinksColors.current.textDisabled,
          ),
        ),
      ],
    );
  }

  Widget _buildTagGrid(BuildContext context, TagSelectionState state) {
    if (state.tags.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'No tags found',
            style: TextStyle(
              fontSize: 14,
              color: KeepLinksColors.current.textDisabled,
            ),
          ),
        ),
      );
    }

    return Flexible(
      child: GridView.builder(
        shrinkWrap: true,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          mainAxisExtent: _tagItemHeightOf(context),
        ),
        itemCount: state.tags.length,
        itemBuilder: (context, index) {
          return _buildTagGridItem(
            context,
            state.tags[index],
            state.selectedTags,
          );
        },
      ),
    );
  }

  Widget _buildTagGridItem(
    BuildContext context,
    TagItem item,
    List<Tag> selectedTags,
  ) {
    final tag = item.tag;
    final isSelected = _isTagSelected(selectedTags, tag);

    return Material(
      color: isSelected
          ? KeepLinksColors.current.selectedFill
          : KeepLinksColors.current.surface,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        onTap: () {
          context.read<TagSelectionBloc>().createTagFocusNode.unfocus();
          context.read<TagSelectionBloc>().add(OnTagToggled(tag));
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? KeepLinksColors.current.primary
                  : KeepLinksColors.current.chipBorder,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Flexible, so the name can lose a pixel when the card's
                    // computed height is slightly short for the device's
                    // font, instead of the card overflowing.
                    Flexible(
                      child: Text(
                        tag.tagName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: _tagNameFontSize,
                          height: _tagTextLineHeight,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? KeepLinksColors.current.accentStrong
                              : KeepLinksColors.current.title,
                        ),
                      ),
                    ),
                    const SizedBox(height: _tagTextGap),
                    Text(
                      '${item.linkCount} links',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: _linkCountFontSize,
                        height: _tagTextLineHeight,
                        fontWeight: FontWeight.w400,
                        color: KeepLinksColors.current.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (!context.read<TagSelectionBloc>().isDefaultTag(tag))
                DeleteIconButton(
                  padding: const EdgeInsets.all(4),
                  onTap: () {
                    context.read<TagSelectionBloc>().add(
                      OnDeleteTagClicked(tag),
                    );
                  },
                ),
              const SizedBox(width: 4),
              _buildTagSelectionIndicator(isSelected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTagSelectionIndicator(bool isSelected) {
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

  Widget _buildApplyButton(BuildContext context, List<Tag> selectedTags) {
    final count = selectedTags.length;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: KeepLinksColors.current.accentStrong,
          foregroundColor: KeepLinksColors.current.onAccent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        // Always enabled so an empty selection (e.g. after "Clear") can be
        // applied to remove all tags from the link.
        onPressed: () {
          context.read<TagSelectionBloc>().createTagFocusNode.unfocus();
          Navigator.pop(context, selectedTags);
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              count == 0
                  ? 'Remove All Tags'
                  : 'Apply $count ${count == 1 ? 'Tag' : 'Tags'}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}
