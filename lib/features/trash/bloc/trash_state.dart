import 'package:equatable/equatable.dart';
import 'package:keep_links/features/trash/bloc/trash_action.dart';
import 'package:keep_links/features/trash/bloc/trash_bloc.dart';

export 'package:keep_links/features/trash/bloc/trash_action.dart';

sealed class TrashState extends Equatable {
  const TrashState();

  @override
  List<Object?> get props => [];
}

final class TrashLoadingState extends TrashState {
  const TrashLoadingState();
}

final class TrashErrorState extends TrashState {
  const TrashErrorState();
}

final class TrashSuccessState extends TrashState {
  const TrashSuccessState({
    this.trashedUrls = const [],
    this.hasAnyTrashedUrls = false,
    this.isProcessing = false,
    this.action,
  });

  final List<TrashedUrl> trashedUrls;

  final bool hasAnyTrashedUrls;

  final bool isProcessing;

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
