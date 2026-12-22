import 'package:json_annotation/json_annotation.dart';
import 'package:keep_links/features/settings/models/backup_folder.dart';
import 'package:keep_links/features/settings/models/backup_link.dart';
import 'package:keep_links/features/settings/models/backup_tag.dart';

part 'backup_data.g.dart';

/// The content of `backup.json`. See `spec/data-backup.md`.
@JsonSerializable(explicitToJson: true)
class BackupData {
  const BackupData({
    required this.folders,
    required this.tags,
    required this.links,
  });

  factory BackupData.fromJson(Map<String, dynamic> json) =>
      _$BackupDataFromJson(json);

  final List<BackupFolder> folders;
  final List<BackupTag> tags;
  final List<BackupLink> links;

  Map<String, dynamic> toJson() => _$BackupDataToJson(this);

  @override
  String toString() {
    return 'BackupData{folders: $folders, tags: $tags, links: $links}';
  }
}
