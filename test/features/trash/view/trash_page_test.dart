import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/mock_url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/trash/bloc/trash_bloc.dart';
import 'package:keep_links/features/trash/bloc/trash_event.dart';
import 'package:keep_links/features/trash/bloc/trash_state.dart';
import 'package:keep_links/features/trash/dialog/trash_confirmation_dialog.dart';
import 'package:keep_links/features/trash/view/trash_page.dart';

class _FakePreviewImageStorage extends PreviewImageStorage {
  @override
  Future<Directory> resolveDirectory() async => Directory.systemTemp;
}

class _DelayedMockUrlStore extends MockUrlStore {
  final Completer<void> restoreGate = Completer<void>();
  final Completer<void> deleteGate = Completer<void>();
  final Completer<void> emptyTrashGate = Completer<void>();

  @override
  Future<void> restoreUrl(int urlId) async {
    await restoreGate.future;
    await super.restoreUrl(urlId);
  }

  @override
  Future<void> deleteTrashedUrl(int urlId) async {
    await deleteGate.future;
    await super.deleteTrashedUrl(urlId);
  }

  @override
  Future<void> emptyTrash() async {
    await emptyTrashGate.future;
    await super.emptyTrash();
  }
}

void main() {
  setUpAll(initLogger);

  const toastChannel = MethodChannel('PonnamKarthik/fluttertoast');
  final toastMessages = <String>[];

  setUp(() {
    toastMessages.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, (call) async {
          if (call.method == 'showToast') {
            final args = call.arguments as Map<Object?, Object?>;
            final msg = args['msg'] as String?;
            if (msg != null) toastMessages.add(msg);
          }
          return true;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(toastChannel, null);
  });

  testWidgets(
    'shows Restore All and Delete All in Trash menu and handles Restore All',
    (tester) async {
      final store = MockUrlStore();
      final defaultFolder = await store.findFolderByName('Defaults');
      final folderId = defaultFolder!.id!;

      await store.createUrl(
        url: Url(
          url: 'https://flutter.dev',
          title: 'Flutter Docs',
          metaImageUrl: '',
          metaDescription: '',
          folderId: folderId,
          createdAt: 1000,
          updatedAt: 1000,
          isFavorite: false,
          trash: true,
        ),
      );
      await store.createUrl(
        url: Url(
          url: 'https://dart.dev',
          title: 'Dart Guide',
          metaImageUrl: '',
          metaDescription: '',
          folderId: folderId,
          createdAt: 2000,
          updatedAt: 2000,
          isFavorite: false,
          trash: true,
        ),
      );

      final bloc = TrashBloc(
        urlStore: store,
        previewImageStorage: _FakePreviewImageStorage(),
      )..add(const OnInitEvent());

      await tester.runAsync(
        () => bloc.stream.firstWhere((s) => s is TrashSuccessState),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<TrashBloc>.value(
            value: bloc,
            child: const TrashView(),
          ),
        ),
      );
      await tester.pump();

      // Menu button is visible.
      expect(find.byIcon(Icons.more_vert_rounded), findsOneWidget);

      // Open menu and verify both options.
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Restore All'), findsOneWidget);
      expect(find.text('Delete All'), findsOneWidget);

      // Tap Delete All -> opens confirmation dialog.
      await tester.tap(find.text('Delete All'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Delete All Links'), findsOneWidget);

      // Cancel closes dialog without deleting.
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        await tester.runAsync(() => store.findTrashedUrls().first),
        hasLength(2),
      );

      // Open menu and tap Restore All.
      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Restore All'));
      await tester.runAsync(
        () => bloc.stream.firstWhere(
          (s) =>
              s is TrashSuccessState && !s.hasAnyTrashedUrls && !s.isProcessing,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        await tester.runAsync(
          () =>
              store.findTrashedUrls().first.timeout(const Duration(seconds: 2)),
        ),
        isEmpty,
      );
      expect(find.text('Trash is empty'), findsOneWidget);
      expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
      expect(toastMessages, ['All Links Restored']);

      await tester.pumpWidget(const SizedBox.shrink());
      unawaited(bloc.close());
      await tester.pump();
    },
  );

  testWidgets('Delete All confirmation empties trash from menu', (
    tester,
  ) async {
    final store = MockUrlStore();
    final defaultFolder = await store.findFolderByName('Defaults');
    final folderId = defaultFolder!.id!;

    await store.createUrl(
      url: Url(
        url: 'https://flutter.dev',
        title: 'Flutter Docs',
        metaImageUrl: '',
        metaDescription: '',
        folderId: folderId,
        createdAt: 1000,
        updatedAt: 1000,
        isFavorite: false,
        trash: true,
      ),
    );

    final bloc = TrashBloc(
      urlStore: store,
      previewImageStorage: _FakePreviewImageStorage(),
    )..add(const OnInitEvent());

    await tester.runAsync(
      () => bloc.stream.firstWhere((s) => s is TrashSuccessState),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<TrashBloc>.value(
          value: bloc,
          child: const TrashView(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Delete All'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Confirm Delete All in dialog.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete All'));
    await tester.runAsync(
      () => bloc.stream.firstWhere(
        (s) =>
            s is TrashSuccessState && !s.hasAnyTrashedUrls && !s.isProcessing,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      await tester.runAsync(
        () => store.findTrashedUrls().first.timeout(const Duration(seconds: 2)),
      ),
      isEmpty,
    );
    expect(find.text('Trash is empty'), findsOneWidget);
    expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
    expect(toastMessages, ['Trash Emptied']);

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(bloc.close());
    await tester.pump();
  });

  testWidgets(
    'shows CircularProgressIndicator left of menu while restoring all',
    (tester) async {
      final store = _DelayedMockUrlStore();
      final defaultFolder = await store.findFolderByName('Defaults');
      final folderId = defaultFolder!.id!;

      await store.createUrl(
        url: Url(
          url: 'https://flutter.dev',
          title: 'Flutter Docs',
          metaImageUrl: '',
          metaDescription: '',
          folderId: folderId,
          createdAt: 1000,
          updatedAt: 1000,
          isFavorite: false,
          trash: true,
        ),
      );

      final bloc = TrashBloc(
        urlStore: store,
        previewImageStorage: _FakePreviewImageStorage(),
      )..add(const OnInitEvent());

      await tester.runAsync(
        () => bloc.stream.firstWhere((s) => s is TrashSuccessState),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<TrashBloc>.value(
            value: bloc,
            child: const TrashView(),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Restore All'));
      await tester.pump();
      await tester.pump();

      final spinnerFinder = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(CircularProgressIndicator),
      );
      final menuFinder = find.byIcon(Icons.more_vert_rounded);
      expect(spinnerFinder, findsOneWidget);
      expect(menuFinder, findsOneWidget);
      expect(
        tester.getCenter(spinnerFinder).dx,
        lessThan(tester.getCenter(menuFinder).dx),
      );

      store.restoreGate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(spinnerFinder, findsNothing);
      expect(toastMessages, ['All Links Restored']);

      await tester.pumpWidget(const SizedBox.shrink());
      unawaited(bloc.close());
      await tester.pump();
    },
  );

  testWidgets('deletes single trashed link immediately without dialog', (
    tester,
  ) async {
    final store = MockUrlStore();
    final defaultFolder = await store.findFolderByName('Defaults');
    final folderId = defaultFolder!.id!;

    await store.createUrl(
      url: Url(
        url: 'https://flutter.dev',
        title: 'Flutter Docs',
        metaImageUrl: '',
        metaDescription: '',
        folderId: folderId,
        createdAt: 1000,
        updatedAt: 1000,
        isFavorite: false,
        trash: true,
      ),
    );

    final bloc = TrashBloc(
      urlStore: store,
      previewImageStorage: _FakePreviewImageStorage(),
    )..add(const OnInitEvent());

    await tester.runAsync(
      () => bloc.stream.firstWhere((s) => s is TrashSuccessState),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<TrashBloc>.value(
          value: bloc,
          child: const TrashView(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.runAsync(
      () => bloc.stream.firstWhere(
        (s) =>
            s is TrashSuccessState && !s.hasAnyTrashedUrls && !s.isProcessing,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(Dialog), findsNothing);
    expect(
      await tester.runAsync(
        () => store.findTrashedUrls().first.timeout(const Duration(seconds: 2)),
      ),
      isEmpty,
    );
    expect(find.text('Trash is empty'), findsOneWidget);
    expect(toastMessages, ['Link Deleted']);

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(bloc.close());
    await tester.pump();
  });

  testWidgets('TrashConfirmationDialog returns false when tapped outside', (
    tester,
  ) async {
    bool? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showDialog<bool>(
                  context: context,
                  builder: (_) => const TrashConfirmationDialog(
                    title: 'Delete All Links',
                    message: 'Confirm?',
                    confirmLabel: 'Delete All',
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Delete All Links'), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Delete All Links'), findsNothing);
    expect(result, isFalse);
  });

  testWidgets(
    'shows CircularProgressIndicator in AppBar while deleting a single link',
    (tester) async {
      final store = _DelayedMockUrlStore();
      final defaultFolder = await store.findFolderByName('Defaults');
      final folderId = defaultFolder!.id!;

      await store.createUrl(
        url: Url(
          url: 'https://flutter.dev',
          title: 'Flutter Docs',
          metaImageUrl: '',
          metaDescription: '',
          folderId: folderId,
          createdAt: 1000,
          updatedAt: 1000,
          isFavorite: false,
          trash: true,
        ),
      );

      final bloc = TrashBloc(
        urlStore: store,
        previewImageStorage: _FakePreviewImageStorage(),
      )..add(const OnInitEvent());

      await tester.runAsync(
        () => bloc.stream.firstWhere((s) => s is TrashSuccessState),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<TrashBloc>.value(
            value: bloc,
            child: const TrashView(),
          ),
        ),
      );
      await tester.pump();

      final spinnerFinder = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(CircularProgressIndicator),
      );
      expect(spinnerFinder, findsNothing);

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pump();
      await tester.pump();

      expect(spinnerFinder, findsOneWidget);

      store.deleteGate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(spinnerFinder, findsNothing);
      expect(find.text('Trash is empty'), findsOneWidget);
      expect(toastMessages, ['Link Deleted']);

      await tester.pumpWidget(const SizedBox.shrink());
      unawaited(bloc.close());
      await tester.pump();
    },
  );

  testWidgets(
    'shows CircularProgressIndicator in AppBar while restoring a single link',
    (tester) async {
      final store = _DelayedMockUrlStore();
      final defaultFolder = await store.findFolderByName('Defaults');
      final folderId = defaultFolder!.id!;

      await store.createUrl(
        url: Url(
          url: 'https://flutter.dev',
          title: 'Flutter Docs',
          metaImageUrl: '',
          metaDescription: '',
          folderId: folderId,
          createdAt: 1000,
          updatedAt: 1000,
          isFavorite: false,
          trash: true,
        ),
      );

      final bloc = TrashBloc(
        urlStore: store,
        previewImageStorage: _FakePreviewImageStorage(),
      )..add(const OnInitEvent());

      await tester.runAsync(
        () => bloc.stream.firstWhere((s) => s is TrashSuccessState),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<TrashBloc>.value(
            value: bloc,
            child: const TrashView(),
          ),
        ),
      );
      await tester.pump();

      final spinnerFinder = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(CircularProgressIndicator),
      );
      expect(spinnerFinder, findsNothing);

      await tester.tap(find.byIcon(Icons.restore_rounded));
      await tester.pump();
      await tester.pump();

      expect(spinnerFinder, findsOneWidget);

      store.restoreGate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(spinnerFinder, findsNothing);
      expect(find.text('Trash is empty'), findsOneWidget);
      expect(toastMessages, ['Link Restored']);

      await tester.pumpWidget(const SizedBox.shrink());
      unawaited(bloc.close());
      await tester.pump();
    },
  );

  testWidgets(
    'shows CircularProgressIndicator in AppBar while deleting all links',
    (tester) async {
      final store = _DelayedMockUrlStore();
      final defaultFolder = await store.findFolderByName('Defaults');
      final folderId = defaultFolder!.id!;

      await store.createUrl(
        url: Url(
          url: 'https://flutter.dev',
          title: 'Flutter Docs',
          metaImageUrl: '',
          metaDescription: '',
          folderId: folderId,
          createdAt: 1000,
          updatedAt: 1000,
          isFavorite: false,
          trash: true,
        ),
      );

      final bloc = TrashBloc(
        urlStore: store,
        previewImageStorage: _FakePreviewImageStorage(),
      )..add(const OnInitEvent());

      await tester.runAsync(
        () => bloc.stream.firstWhere((s) => s is TrashSuccessState),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<TrashBloc>.value(
            value: bloc,
            child: const TrashView(),
          ),
        ),
      );
      await tester.pump();

      final spinnerFinder = find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(CircularProgressIndicator),
      );
      expect(spinnerFinder, findsNothing);

      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Delete All'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete All'));
      await tester.pump();
      await tester.pump();

      expect(spinnerFinder, findsOneWidget);

      store.emptyTrashGate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(spinnerFinder, findsNothing);
      expect(find.text('Trash is empty'), findsOneWidget);
      expect(toastMessages, ['Trash Emptied']);

      await tester.pumpWidget(const SizedBox.shrink());
      unawaited(bloc.close());
      await tester.pump();
    },
  );
}
