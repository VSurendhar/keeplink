import 'package:equatable/equatable.dart';
import 'package:keep_links/features/trash/bloc/trash_action.dart';
import 'package:keep_links/features/trash/bloc/trash_bloc.dart';

export 'package:keep_links/features/trash/bloc/trash_action.dart';

sealed class TrashState extends Equatable {
  const TrashState();

  @override
  List<Object?> get props => [];
}

/// The trash is being loaded.
final class TrashLoadingState extends TrashState {
  const TrashLoadingState();
}

/// The trash couldn't be loaded.
final class TrashErrorState extends TrashState {
  const TrashErrorState();
}

/// The trash is loaded and shown.
final class TrashSuccessState extends TrashState {
  const TrashSuccessState({
    this.trashedUrls = const [],
    this.hasAnyTrashedUrls = false,
    this.isProcessing = false,
    this.action,
  });

  /// The trashed URLs matching the search, most recently trashed first.
  final List<TrashedUrl> trashedUrls;

  /// Whether there is at least one URL in the trash, regardless of search.
  final bool hasAnyTrashedUrls;

  /// Whether a restore, delete or empty is running. Other operations are
  /// ignored meanwhile, so one can't be started twice.
  final bool isProcessing;

  /// One-shot UI action for the view to perform, or `null` if there is none.
  final TrashAction? action;

  @override
  List<Object?> get props => [
    trashedUrls,
    hasAnyTrashedUrls,
    isProcessing,
    action,
  ];

  TrashSuccessState copyWith({
    List<TrashedUrl>? trashedUrls,
    bool? hasAnyTrashedUrls,
    bool? isProcessing,
    TrashAction? action,
    bool clearAction = false,
  }) {
    return TrashSuccessState(
      trashedUrls: trashedUrls ?? this.trashedUrls,
      hasAnyTrashedUrls: hasAnyTrashedUrls ?? this.hasAnyTrashedUrls,
      isProcessing: isProcessing ?? this.isProcessing,
      action: clearAction ? null : (action ?? this.action),
    );
  }

  @override
  String toString() {
    return 'TrashSuccessState{trashedUrls: $trashedUrls, hasAnyTrashedUrls: $hasAnyTrashedUrls, isProcessing: $isProcessing, action: $action}';
  }
}
