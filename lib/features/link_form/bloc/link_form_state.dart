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

final class LinkFormLoadingState extends LinkFormState {
  const LinkFormLoadingState();

  @override
  String toString() => 'LinkFormLoadingState{}';
}

final class LinkFormErrorState extends LinkFormState {
  const LinkFormErrorState();

  @override
  String toString() => 'LinkFormErrorState{}';
}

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

  final bool isSaving;

  final String? previewImageName;

  final bool isSavingPreviewImage;

  /// The link as it was when the page opened, which [hasChanges] compares
  /// against. Also supplies the fields the form doesn't show.
  final Url? savedUrl;

  /// Loaded separately because tags live in the `url_tag` table.
  final List<Tag> savedTags;

  /// Disables the trash icon and Save, so a second tap can't trash or save the
  /// link again.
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
