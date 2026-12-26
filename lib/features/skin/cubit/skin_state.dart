import 'package:equatable/equatable.dart';
import 'package:keep_links/core/data/hive/models/app_settings.dart';
import 'package:keep_links/features/skin/cubit/skin_action.dart';

export 'package:keep_links/features/skin/cubit/skin_action.dart';

final class SkinState extends Equatable {
  const SkinState({required this.skin, this.action});

  final AppSkin skin;
  final SkinAction? action;

  SkinState copyWith({
    AppSkin? skin,
    SkinAction? action,
    bool clearAction = false,
  }) {
    return SkinState(
      skin: skin ?? this.skin,
      action: clearAction ? null : (action ?? this.action),
    );
  }

  @override
  List<Object?> get props => [skin, action];

  @override
  String toString() => 'SkinState{skin: $skin, action: $action}';
}
