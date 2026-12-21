import 'package:equatable/equatable.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/features/link_form/bloc/link_form_action.dart';

export 'package:keep_links/features/link_form/bloc/link_form_action.dart';

sealed class LinkFormState extends Equatable {
  const LinkFormState();

  @override
  List<Object?> get props => [];
}

/// The folder (and, when editing, the link's tags) is being loaded. The form
/// isn't shown, so nothing can be changed yet.
final class LinkFormLoadingState extends LinkFormState {
  const LinkFormLoadingState();

  @override
  String toString() => 'LinkFormLoadingState{}';
}

/// The folder or the link's tags couldn't be loaded.
final class LinkFormErrorState extends LinkFormState {
  const LinkFormErrorState();

  @override
  String toString() => 'LinkFormErrorState{}';
}

/// Everything is loaded and the form is shown.
final class LinkFormSuccessState extends LinkFormState {
  const LinkFormSuccessState({
    required this.urlTitle,
    required this.urlString,
    this.imageUrl = '',
    required this.selectedFolder,
    required this.selectedTags,
    this.isSaving = false,
    this.previewImageName,
    this.isSavingPreviewImage = false,
    this.savedUrl,
    this.savedTags = const [],
    this.isMovingToTrash = false,
    this.action,
  });

  /// An empty form to add a link, saved in [folder] unless the user picks
  /// another.
  factory LinkFormSuccessState.forNewLink({
    required Folder folder,
    String? initialUrlString,
  }) {
    return LinkFormSuccessState(
      urlTitle: '',
      urlString: initialUrlString ?? '',
      selectedFolder: folder,
      selectedTags: const [],
    );
  }

  /// A form filled with the saved [link], its [folder] and its [tags], to
  /// edit it.
  factory LinkFormSuccessState.forSavedLink(
    Url link, {
    required Folder folder,
    required List<Tag> tags,
  }) {
    return LinkFormSuccessState(
      urlTitle: link.title,
      urlString: link.url,
      imageUrl: link.metaImageUrl,
      selectedFolder: folder,
      selectedTags: tags,
      previewImageName: link.previewImageName,
      savedUrl: link,
      savedTags: tags,
    );
  }

  final String urlTitle;
  final String urlString;
  final String imageUrl;
  final Folder selectedFolder;
  final List<Tag> selectedTags;

  /// Whether a save is in progress; drives the Save button's loading state.
  final bool isSaving;

  /// File name of the stored preview image, or `null` if none was picked.
  final String? previewImageName;

  /// Whether a picked image is being copied into storage; drives the preview
  /// box's spinner and keeps the Save button disabled.
  final bool isSavingPreviewImage;

  /// The saved link being edited, as it was when the page opened, or `null`
  /// when adding a new link.
  ///
  /// [urlTitle] and [urlString] start as its title and URL but change as the
  /// user types, so this is the "before" that [hasChanges] compares them
  /// with. Saving also takes the fields the form doesn't show from it (id,
  /// meta image and description).
  final Url? savedUrl;

  /// The tags [savedUrl] had when the page opened, the "before" of
  /// [selectedTags] for [hasChanges]. Empty when adding.
  ///
  /// [savedUrl] can't give them: a link stores only its folder id, and its
  /// tags live in the `url_tag` table, so they are loaded separately.
  final List<Tag> savedTags;

  /// Whether the edited link is being moved to the trash. Not drawn on its
  /// own: it disables the trash icon and the Save button until the move
  /// finishes, so a second tap can't trash or save the link again.
  final bool isMovingToTrash;
  final LinkFormAction? action;

  LinkFormSuccessState copyWith({
    String? urlName,
    String? urlString,
    String? imageUrl,
    Folder? selectedFolder,
    List<Tag>? selectedTags,
    bool? isSaving,
    String? previewImageName,
    bool? isSavingPreviewImage,
    bool? isMovingToTrash,
    LinkFormAction? action,
    bool clearAction = false,
  }) {
    return LinkFormSuccessState(
      urlTitle: urlName ?? this.urlTitle,
      urlString: urlString ?? this.urlString,
      imageUrl: imageUrl ?? this.imageUrl,
      selectedFolder: selectedFolder ?? this.selectedFolder,
      selectedTags: selectedTags ?? this.selectedTags,
      isSaving: isSaving ?? this.isSaving,
      previewImageName: previewImageName ?? this.previewImageName,
      isSavingPreviewImage: isSavingPreviewImage ?? this.isSavingPreviewImage,
      savedUrl: savedUrl,
      savedTags: savedTags,
      isMovingToTrash: isMovingToTrash ?? this.isMovingToTrash,
      action: clearAction ? null : (action ?? this.action),
    );
  }

  bool get isEditing => savedUrl != null;

  /// Whether anything differs from [savedUrl]. Always `true` when adding.
  bool get hasChanges {
    final link = savedUrl;
    if (link == null) return true;
    final tagIds = selectedTags.map((tag) => tag.id).toSet();
    final savedTagIds = savedTags.map((tag) => tag.id).toSet();
    return urlTitle.trim() != link.title ||
        urlString.trim() != link.url ||
        previewImageName != link.previewImageName ||
        selectedFolder.id != link.folderId ||
        tagIds.length != savedTagIds.length ||
        !tagIds.containsAll(savedTagIds);
  }

  bool get isSaveEnabled =>
      !isSavingPreviewImage &&
      !isMovingToTrash &&
      urlTitle.trim().isNotEmpty &&
      urlString.trim().isNotEmpty &&
      selectedFolder.folderName.trim().isNotEmpty &&
      hasChanges;

  bool get isMoveToTrashEnabled => !isSaving && !isMovingToTrash;

  @override
  List<Object?> get props => [
    urlTitle,
    urlString,
    imageUrl,
    selectedFolder,
    selectedTags,
    isSaving,
    previewImageName,
    isSavingPreviewImage,
    savedUrl,
    savedTags,
    isMovingToTrash,
    action,
  ];

  @override
  String toString() {
    return 'LinkFormSuccessState{urlName: $urlTitle, urlString: $urlString, imageUrl: $imageUrl, selectedFolder: $selectedFolder, selectedTags: $selectedTags, isSaving: $isSaving, previewImageName: $previewImageName, isSavingPreviewImage: $isSavingPreviewImage, savedUrl: $savedUrl, savedTags: $savedTags, isMovingToTrash: $isMovingToTrash, action: $action}';
  }
}
