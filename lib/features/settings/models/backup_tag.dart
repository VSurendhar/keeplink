import 'package:json_annotation/json_annotation.dart';

part 'backup_tag.g.dart';

/// A tag in `backup.json`. [id] is a counter made for the backup, not the
/// database id.
@JsonSerializable()
class BackupTag {
  const BackupTag({required this.id, required this.name, required this.trash});

  factory BackupTag.fromJson(Map<String, dynamic> json) =>
      _$BackupTagFromJson(json);

  final int id;
  final String name;
  final bool trash;

  Map<String, dynamic> toJson() => _$BackupTagToJson(this);

  @override
  String toString() {
    return 'BackupTag{id: $id, name: $name, trash: $trash}';
  }
}
