class CorruptedBackupException implements Exception {
  const CorruptedBackupException(this.reason);

  final String reason;

  @override
  String toString() => 'CorruptedBackupException: $reason';
}
