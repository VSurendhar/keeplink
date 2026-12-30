import 'package:json_annotation/json_annotation.dart';

part 'backup_link.g.dart';

@JsonSerializable()
class BackupLink {
  const BackupLink({
    required this.url,
    required this.title,
    required this.metaImageUrl,
    required this.metaDescription,
    required this.folderId,
    required this.tagIds,
    required this.createdAt,
    required this.updatedAt,
    required this.previewImageName,
    required this.trash,
  });

  factory BackupLink.fromJson(Map<String, dynamic> json) =>
      _$BackupLinkFromJson(json);

  final String url;
  final String title;
  final String metaImageUrl;
  final String metaDescription;

  final int folderId;

  final List<int> tagIds;

  final int createdAt;
  final int updatedAt;

  final String? previewImageName;

  final bool trash;

  Map<String, dynamic> toJson() => _$BackupLinkToJson(this);

  @override
  String toString() {
    return 'BackupLink{url: $url, title: $title, metaImageUrl: $metaImageUrl, metaDescription: $metaDescription, folderId: $folderId, tagIds: $tagIds, createdAt: $createdAt, updatedAt: $updatedAt, previewImageName: $previewImageName, trash: $trash}';
  }
}
