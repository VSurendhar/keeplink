// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_folder.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BackupFolder _$BackupFolderFromJson(Map<String, dynamic> json) => BackupFolder(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      trash: json['trash'] as bool,
    );

Map<String, dynamic> _$BackupFolderToJson(BackupFolder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'trash': instance.trash,
    };
