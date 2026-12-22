import 'package:equatable/equatable.dart';

final class StartupSweepState extends Equatable {
  const StartupSweepState({this.isSweeping = false, this.deletedCount = 0});

  final bool isSweeping;

  /// Number of unused preview images the last sweep deleted.
  final int deletedCount;

  StartupSweepState copyWith({bool? isSweeping, int? deletedCount}) {
    return StartupSweepState(
      isSweeping: isSweeping ?? this.isSweeping,
      deletedCount: deletedCount ?? this.deletedCount,
    );
  }

  @override
  List<Object?> get props => [isSweeping, deletedCount];

  @override
  String toString() {
    return 'StartupSweepState{isSweeping: $isSweeping, deletedCount: $deletedCount}';
  }
}
