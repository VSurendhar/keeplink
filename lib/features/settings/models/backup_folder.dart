import 'package:json_annotation/json_annotation.dart';

part 'backup_folder.g.dart';

/// A folder in `backup.json`. [id] is a counter made for the backup, not the
/// database id.
@JsonSerializable()
class BackupFolder {
  const BackupFolder({
    required this.id,
    required this.name,
    required this.trash,
  });

  factory BackupFolder.fromJson(Map<String, dynamic> json) =>
      _$BackupFolderFromJson(json);

  final int id;
  final String name;
  final bool trash;

  Map<String, dynamic> toJson() => _$BackupFolderToJson(this);

  @override
  String toString() {
    return 'BackupFolder{id: $id, name: $name, trash: $trash}';
  }
}
