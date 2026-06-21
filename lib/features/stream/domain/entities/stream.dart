class StreamEntity {
  final String streamId;
  final String title;
  final String status;
  final String watchUrl;
  final String? category;
  final String? streamType;
  final String? hostUrl;
  final String? hostKey;
  final DateTime? createdAt;
  final DateTime? startedAt;
  final DateTime? endedAt;

  const StreamEntity({
    required this.streamId,
    required this.title,
    required this.status,
    required this.watchUrl,
    this.category,
    this.streamType,
    this.hostUrl,
    this.hostKey,
    this.createdAt,
    this.startedAt,
    this.endedAt,
  });
}
