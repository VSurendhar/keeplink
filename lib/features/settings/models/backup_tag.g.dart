// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_tag.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BackupTag _$BackupTagFromJson(Map<String, dynamic> json) => BackupTag(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      trash: json['trash'] as bool,
    );

Map<String, dynamic> _$BackupTagToJson(BackupTag instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'trash': instance.trash,
    };
