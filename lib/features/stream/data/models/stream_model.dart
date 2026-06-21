import '../../domain/entities/stream.dart';

class StreamModel extends StreamEntity {
  const StreamModel({
    required super.streamId,
    required super.title,
    required super.status,
    required super.watchUrl,
    super.category,
    super.streamType,
    super.hostUrl,
    super.hostKey,
    super.createdAt,
    super.startedAt,
    super.endedAt,
  });

  factory StreamModel.fromJson(Map<String, dynamic> json) {
    return StreamModel(
      streamId: json['stream_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      status: json['status']?.toString() ?? 'CREATED',
      watchUrl: json['watch_url']?.toString() ?? '',
      category: json['category']?.toString(),
      streamType: json['stream_type']?.toString(),
      hostUrl: json['host_url']?.toString(),
      hostKey: json['host_key']?.toString(),
      createdAt: _parseDate(json['created_at']),
      startedAt: _parseDate(json['started_at']),
      endedAt: _parseDate(json['ended_at']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
