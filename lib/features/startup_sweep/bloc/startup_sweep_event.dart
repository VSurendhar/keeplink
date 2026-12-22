import 'package:equatable/equatable.dart';

sealed class StartupSweepEvent extends Equatable {
  const StartupSweepEvent();

  @override
  List<Object?> get props => [];
}

/// Deletes the stored preview images that no link, saved or trashed, uses.
final class OnSweepRequested extends StartupSweepEvent {
  const OnSweepRequested();
}
