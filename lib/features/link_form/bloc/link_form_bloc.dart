import 'package:bloc/bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:keep_links/core/utils/app_defaults.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/exception/duplicate_title_exception.dart';
import 'package:keep_links/core/data/database/exception/duplicate_url_exception.dart';
import 'package:keep_links/core/data/database/exception/folder_not_found_exception.dart';
import 'package:keep_links/core/data/database/exception/tag_not_found_exception.dart';
import 'package:keep_links/core/data/database/exception/url_not_found_exception.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/features/link_form/bloc/link_form_event.dart';
import 'package:keep_links/features/link_form/bloc/link_form_state.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/utils/link_validator.dart';

class LinkFormBloc extends Bloc<LinkFormEvent, LinkFormState> {
  /// Adds a new link, or edits the saved [savedUrl] when it is given or receive the Link text in initialUrlString.
  LinkFormBloc({
    required this.urlStore,
    required this.previewImageStorage,
    this.savedUrl,
    this.initialUrlString,
    this.initialFolderId,
  }) : super(const LinkFormLoadingState()) {
    nameController = TextEditingController();
    urlController = TextEditingController();
    urlFocusNode = FocusNode();

    on<OnInitEvent>(_onInit);
    on<OnNameChanged>(_onNameChanged);
    on<OnUrlChanged>(_onUrlChanged);
    on<OnShowFolderSheetRequested>(_onShowFolderSheetRequested);
    on<OnShowTagSheetRequested>(_onShowTagSheetRequested);
    on<OnFolderSelected>(_onFolderSelected);
    on<OnTagsSelected>(_onTagsSelected);
    on<OnTagRemoved>(_onTagRemoved);
    on<OnShowPreviewImageSourceSheetRequested>(
      _onShowPreviewImageSourceSheetRequested,
    );
    on<OnPickPreviewImageRequested>(_onPickPreviewImageRequested);
    on<OnSaveClicked>(_onSaveClicked);
    on<OnMoveToTrashClicked>(_onMoveToTrashClicked);
    on<OnActionHandled>(_onActionHandled);
  }

  final UrlStore urlStore;
  final PreviewImageStorage previewImageStorage;

  /// The saved link to edit, or `null` to add a new one.
  final Url? savedUrl;
  late final TextEditingController nameController;
  late final TextEditingController urlController;
  late final FocusNode urlFocusNode;

  final String? initialUrlString;
  final int? initialFolderId;

  /// Whether the page edits a saved link; known before the form is loaded,
  /// for the page title.
  bool get isEditing => savedUrl != null;

  @override
  Future<void> close() {
    nameController.dispose();
    urlController.dispose();
    urlFocusNode.dispose();
    return super.close();
  }

  /// Loads what the form needs: the default folder when adding, or the edited
  /// link's folder and tags when editing. Also sent by the Retry button.
  Future<void> _onInit(OnInitEvent event, Emitter<LinkFormState> emit) async {
    emit(const LinkFormLoadingState());
    final url = savedUrl;
    try {
      final successState = url == null || initialUrlString != null
          ? await _loadNewLinkForm()
          : await _loadSavedLinkForm(url);
      nameController.text = successState.urlTitle;
      urlController.text = successState.urlString;
      emit(successState);
    } catch (e, st) {
      logError('Failed to load the url form', e, stackTrace: st);
      emit(const LinkFormErrorState());
    }
  }

  /// Takes the folder from the database, so a link saved without opening the
  /// folder sheet has a folder id.
  Future<LinkFormSuccessState> _loadNewLinkForm() async {
    final folderId = initialFolderId;
    return LinkFormSuccessState.forNewLink(
      folder: folderId == null
          ? await _findDefaultFolder()
          : await _findFolder(folderId),
      initialUrlString: initialUrlString,
    );
  }

  Future<Folder> _findDefaultFolder() async {
    final folderName = AppDefaults.defaultFolders.first.folderName;
    final folder = await urlStore.findFolderByName(folderName);
    if (folder == null) {
      throw StateError('Default folder "$folderName" not found');
    }
    return folder;
  }

  Future<Folder> _findFolder(int folderId) async {
    final folder = await urlStore.findFolderById(folderId);
    if (folder == null) {
      throw FolderNotFoundException(folderId);
    }
    return folder;
  }

  /// A form filled with [url], with its folder and tags, which the link has
  /// only as ids.
  Future<LinkFormSuccessState> _loadSavedLinkForm(Url url) async {
    final urlId = url.id;
    if (urlId == null) {
      throw ArgumentError('A saved link always has an id', 'link');
    }
    final folder = await _findFolder(url.folderId);
    final tags = await urlStore.findTagsForUrlId(urlId);
    return LinkFormSuccessState.forSavedLink(url, folder: folder, tags: tags);
  }

  /// Emits [update] applied to the form. Does nothing unless the form is
  /// shown.
  void _updateSuccessState(
    Emitter<LinkFormState> emit,
    LinkFormSuccessState Function(LinkFormSuccessState state) update,
  ) {
    final state = this.state;
    if (state is! LinkFormSuccessState) return;
    emit(update(state));
  }

  void _onNameChanged(OnNameChanged event, Emitter<LinkFormState> emit) {
    final characters = event.name.characters;
    final name = characters.length > AppDefaults.linkNameMaxLength
        ? characters.take(AppDefaults.linkNameMaxLength).toString()
        : event.name;
    if (nameController.text != name) {
      nameController.value = TextEditingValue(
        text: name,
        selection: TextSelection.collapsed(offset: name.length),
      );
    }
    _updateSuccessState(emit, (state) => state.copyWith(urlName: name));
  }

  void _onUrlChanged(OnUrlChanged event, Emitter<LinkFormState> emit) {
    if (urlController.text != event.url) {
      urlController.text = event.url;
    }
    _updateSuccessState(emit, (state) => state.copyWith(urlString: event.url));
  }

  void _onShowFolderSheetRequested(
    OnShowFolderSheetRequested event,
    Emitter<LinkFormState> emit,
  ) {
    _updateSuccessState(
      emit,
      (state) => state.copyWith(action: const ShowFolderSelectionSheetAction()),
    );
  }

  void _onShowTagSheetRequested(
    OnShowTagSheetRequested event,
    Emitter<LinkFormState> emit,
  ) {
    _updateSuccessState(
      emit,
      (state) => state.copyWith(action: const ShowTagSelectionSheetAction()),
    );
  }

  void _onFolderSelected(OnFolderSelected event, Emitter<LinkFormState> emit) {
    _updateSuccessState(
      emit,
      (state) => state.copyWith(selectedFolder: event.folder),
    );
  }

  void _onTagsSelected(OnTagsSelected event, Emitter<LinkFormState> emit) {
    _updateSuccessState(
      emit,
      (state) => state.copyWith(selectedTags: event.tags),
    );
  }

  void _onTagRemoved(OnTagRemoved event, Emitter<LinkFormState> emit) {
    _updateSuccessState(
      emit,
      (state) => state.copyWith(
        selectedTags: List<Tag>.from(state.selectedTags)..remove(event.tag),
      ),
    );
  }

  void _onShowPreviewImageSourceSheetRequested(
    OnShowPreviewImageSourceSheetRequested event,
    Emitter<LinkFormState> emit,
  ) {
    final state = this.state;
    if (state is! LinkFormSuccessState || state.isSavingPreviewImage) return;
    emit(state.copyWith(action: const ShowPreviewImageSourceSheetAction()));
  }

  /// Pick → crop → store. Cancelling the picker or cropper changes nothing.
  ///
  /// A replaced image isn't deleted here, even one picked earlier on this
  /// screen: preview images are deleted only by the startup sweep, once no
  /// link uses them.
  Future<void> _onPickPreviewImageRequested(
    OnPickPreviewImageRequested event,
    Emitter<LinkFormState> emit,
  ) async {
    final state = this.state;
    if (state is! LinkFormSuccessState || state.isSavingPreviewImage) return;

    final CroppedFile? croppedFile;
    try {
      croppedFile = await previewImageStorage.pickAndCrop(event.source);
    } catch (e, st) {
      logError('Failed to pick or crop preview image', e, stackTrace: st);
      _updateSuccessState(
        emit,
        (state) =>
            state.copyWith(action: const ShowToast('Could not open the image')),
      );
      return;
    }
    if (croppedFile == null) return;
    _updateSuccessState(
      emit,
      (state) => state.copyWith(isSavingPreviewImage: true),
    );
    try {
      final fileName = await previewImageStorage.store(croppedFile);
      _updateSuccessState(
        emit,
        (state) => state.copyWith(
          previewImageName: fileName,
          isSavingPreviewImage: false,
        ),
      );
    } catch (e, st) {
      logError('Failed to store preview image', e, stackTrace: st);
      _updateSuccessState(
        emit,
        (state) => state.copyWith(
          isSavingPreviewImage: false,
          action: const ShowToast('Error While Saving Image'),
        ),
      );
    }
  }

  Future<void> _onSaveClicked(
    OnSaveClicked event,
    Emitter<LinkFormState> emit,
  ) async {
    final state = this.state;
    if (state is! LinkFormSuccessState) return;
    if (state.isSaving || !state.isSaveEnabled) return;

    final urlString = state.urlString.trim();
    if (!LinkValidator.isValid(urlString)) {
      emit(state.copyWith(action: const ShowToast('Enter a valid link')));
      return;
    }

    // The folder comes from the database, so it always has an id.
    final folderId = state.selectedFolder.id;
    if (folderId == null) return;
    // Selected tags always come from the database, so they all have an id.
    final tagIds = state.selectedTags.map((tag) => tag.id).nonNulls.toList();
    final link = state.savedUrl;

    emit(state.copyWith(isSaving: true));
    try {
      if (link == null) {
        final now = DateTime.now().millisecondsSinceEpoch;
        await urlStore.createUrl(
          url: Url(
            url: state.urlString.trim(),
            title: state.urlTitle.trim(),
            metaImageUrl: state.imageUrl,
            metaDescription: '',
            folderId: folderId,
            createdAt: now,
            updatedAt: now,
            previewImageName: state.previewImageName,
          ),
          tagIds: tagIds,
        );
      } else {
        // The store sets updatedAt and keeps createdAt and trash.
        await urlStore.updateUrl(
          url: link.copyWith(
            url: state.urlString.trim(),
            title: state.urlTitle.trim(),
            folderId: folderId,
            previewImageName: state.previewImageName,
          ),
          tagIds: tagIds,
        );
      }
      _updateSuccessState(
        emit,
        (successState) => successState.copyWith(
          isSaving: false,
          action: CloseWithMessage(
            link == null ? 'Link Saved' : 'Link Updated',
          ),
        ),
      );
    } on UrlNotFoundException catch (e, st) {
      // The link was moved to the trash or deleted elsewhere.
      _onSaveFailed(emit, 'Link no longer exists', e, st);
    } on DuplicateUrlException catch (e, st) {
      _onSaveFailed(emit, 'Link already exists', e, st);
    } on DuplicateTitleException catch (e, st) {
      _onSaveFailed(emit, 'A link with this name already exists', e, st);
    } on FolderNotFoundException catch (e, st) {
      final folder = state.selectedFolder;
      final name = folder.id == e.folderId ? folder.folderName : 'Selected';
      _onSaveFailed(emit, '$name Folder does not exist', e, st);
    } on TagNotFoundException catch (e, st) {
      final tag = state.selectedTags.where((tag) => tag.id == e.tagId);
      final name = tag.firstOrNull?.tagName ?? 'Selected';
      _onSaveFailed(emit, '$name Tag does not exist', e, st);
    } catch (e, st) {
      _onSaveFailed(emit, 'Error While Saving Link', e, st);
    }
  }

  void _onSaveFailed(
    Emitter<LinkFormState> emit,
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    logError('Failed to save link', error, stackTrace: stackTrace);
    _updateSuccessState(
      emit,
      (state) => state.copyWith(isSaving: false, action: ShowToast(message)),
    );
  }

  /// Moves the edited link to the trash right away, without asking: it can be
  /// restored from the trash page.
  Future<void> _onMoveToTrashClicked(
    OnMoveToTrashClicked event,
    Emitter<LinkFormState> emit,
  ) async {
    final state = this.state;
    if (state is! LinkFormSuccessState) return;
    final linkId = state.savedUrl?.id;
    if (linkId == null || !state.isMoveToTrashEnabled) return;

    emit(state.copyWith(isMovingToTrash: true));
    try {
      await urlStore.moveUrlToTrash(linkId);
      _updateSuccessState(
        emit,
        (successState) => successState.copyWith(
          isMovingToTrash: false,
          action: const CloseWithMessage('Link Moved to Trash'),
        ),
      );
    } on UrlNotFoundException catch (e, st) {
      _onMoveToTrashFailed(emit, 'Link no longer exists', e, st);
    } catch (e, st) {
      _onMoveToTrashFailed(emit, 'Error While Moving Link to Trash', e, st);
    }
  }

  void _onMoveToTrashFailed(
    Emitter<LinkFormState> emit,
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    logError('Failed to move link to trash', error, stackTrace: stackTrace);
    _updateSuccessState(
      emit,
      (state) =>
          state.copyWith(isMovingToTrash: false, action: ShowToast(message)),
    );
  }

  void _onActionHandled(OnActionHandled event, Emitter<LinkFormState> emit) {
    _updateSuccessState(emit, (state) => state.copyWith(clearAction: true));
  }
}
