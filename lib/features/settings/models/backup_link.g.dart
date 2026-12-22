// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_link.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BackupLink _$BackupLinkFromJson(Map<String, dynamic> json) => BackupLink(
      url: json['url'] as String,
      title: json['title'] as String,
      metaImageUrl: json['metaImageUrl'] as String,
      metaDescription: json['metaDescription'] as String,
      folderId: (json['folderId'] as num).toInt(),
      tagIds: (json['tagIds'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      createdAt: (json['createdAt'] as num).toInt(),
      updatedAt: (json['updatedAt'] as num).toInt(),
      previewImageName: json['previewImageName'] as String?,
      trash: json['trash'] as bool,
    );

Map<String, dynamic> _$BackupLinkToJson(BackupLink instance) =>
    <String, dynamic>{
      'url': instance.url,
      'title': instance.title,
      'metaImageUrl': instance.metaImageUrl,
      'metaDescription': instance.metaDescription,
      'folderId': instance.folderId,
      'tagIds': instance.tagIds,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
      'previewImageName': instance.previewImageName,
      'trash': instance.trash,
    };
