import 'package:bloc/bloc.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/startup_sweep/bloc/startup_sweep_event.dart';
import 'package:keep_links/features/startup_sweep/bloc/startup_sweep_state.dart';

/// Cleans up the preview image folder when the app starts. See
/// `spec/startup_sweep.md`.
///
/// An image is in use while any link points to it, saved or trashed, so only
/// images that no link points to are deleted. Links are never changed: a link
/// whose image file is missing is only logged.
class StartupSweepBloc extends Bloc<StartupSweepEvent, StartupSweepState> {
  StartupSweepBloc({
    required PreviewImageStorage previewImageStorage,
    required UrlStore urlStore,
  }) : _previewImageStorage = previewImageStorage,
       _urlStore = urlStore,
       super(const StartupSweepState()) {
    on<OnSweepRequested>(_onSweepRequested);
  }

  final PreviewImageStorage _previewImageStorage;
  final UrlStore _urlStore;

  Future<void> _onSweepRequested(
    OnSweepRequested event,
    Emitter<StartupSweepState> emit,
  ) async {
    // The mock store has no images, so every stored image would look unused.
    if (UrlStoreSwitcher.isMock) return;

    emit(state.copyWith(isSweeping: true));
    var deletedCount = 0;
    try {
      // findAllUrl() skips trashed links, so ask for them separately.
      final savedUrls = await _urlStore.findAllUrl().first;
      final trashedUrls = await _urlStore.findTrashedUrls().first;
      final usedNames = _imageNamesOf([...savedUrls, ...trashedUrls]);
      final storedNames = (await _previewImageStorage.listFileNames()).toSet();

      for (final url in savedUrls) {
        final name = url.previewImageName;
        if (name != null && !storedNames.contains(name)) {
          logError('Saved link ${url.id} has no image file: $name', null);
        }
      }

      for (final name in storedNames.difference(usedNames)) {
        try {
          await _previewImageStorage.delete(name);
          deletedCount++;
        } catch (e, st) {
          logError('Failed to delete unused image $name', e, stackTrace: st);
        }
      }
    } catch (e, st) {
      logError('Failed to sweep unused preview images', e, stackTrace: st);
    }
    emit(state.copyWith(isSweeping: false, deletedCount: deletedCount));
  }

  Set<String> _imageNamesOf(List<Url> urls) =>
      urls.map((url) => url.previewImageName).whereType<String>().toSet();
}
