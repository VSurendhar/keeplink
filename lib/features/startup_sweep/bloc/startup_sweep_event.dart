import 'package:equatable/equatable.dart';

sealed class StartupSweepEvent extends Equatable {
  const StartupSweepEvent();

  @override
  List<Object?> get props => [];
}

final class OnSweepRequested extends StartupSweepEvent {
  const OnSweepRequested();
}
