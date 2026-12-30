import 'package:equatable/equatable.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/features/folder/bloc/folder_action.dart';

export 'package:keep_links/features/folder/bloc/folder_action.dart';

sealed class FolderState extends Equatable {
  const FolderState();

  @override
  List<Object?> get props => [];
}

final class FolderLoadingState extends FolderState {
  const FolderLoadingState();
}

final class FolderErrorState extends FolderState {
  const FolderErrorState();
}

final class FolderSuccessState extends FolderState {
  const FolderSuccessState({
    this.folderItemsList = const [],
    this.isFolderCreating = false,
    this.action,
    this.totalAvailableUrl = 0,
  });

  final List<FolderItem> folderItemsList;

  final bool isFolderCreating;

  final FolderAction? action;

  final int totalAvailableUrl;

  @override
  List<Object?> get props => [
    folderItemsList,
    isFolderCreating,
    action,
    totalAvailableUrl,
  ];

  FolderSuccessState copyWith({
    List<FolderItem>? folderItemsList,
    bool? isFolderCreating,
    FolderAction? action,
    bool clearAction = false,
    int? totalAvailableUrl,
  }) {
    return FolderSuccessState(
      folderItemsList: folderItemsList ?? this.folderItemsList,
      isFolderCreating: isFolderCreating ?? this.isFolderCreating,
      action: clearAction ? null : (action ?? this.action),
      totalAvailableUrl: totalAvailableUrl ?? this.totalAvailableUrl,
    );
  }

  @override
  String toString() {
    return 'FolderSuccessState{folderItemsList: $folderItemsList, isFolderCreating: $isFolderCreating, action: $action, totalAvailableUrl: $totalAvailableUrl}';
  }
}

class FolderItem extends Equatable {
  const FolderItem({
    required this.folder,
    required this.totalUrl,
    required this.firstUrl,
  });

  final Folder folder;

  final int totalUrl;

  final String? firstUrl;

  @override
  List<Object?> get props => [folder.id, folder.folderName, totalUrl, firstUrl];

  @override
  String toString() {
    return 'FolderItem{folder: $folder, totalUrl: $totalUrl, firstUrl: $firstUrl}';
  }
}
