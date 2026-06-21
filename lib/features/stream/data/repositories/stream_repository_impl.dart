import '../../../../core/network/api_client.dart';
import '../../domain/entities/stream.dart';
import '../../domain/repositories/stream_repository.dart';
import '../models/stream_model.dart';

class StreamRepositoryImpl implements StreamRepository {
  final ApiClient apiClient;

  StreamRepositoryImpl(this.apiClient);

  @override
  Future<StreamEntity> createStream({
    required String title,
    String? category,
    String? streamType,
  }) async {
    print('Creating stream at ${apiClient.dio.options.baseUrl}/streams');
    print('Title: $title, Category: $category, Type: $streamType');
    final response = await apiClient.post<Map<String, dynamic>>(
      '/streams',
      data: {
        'title': title,
        if (category != null && category.isNotEmpty) 'category': category,
        if (streamType != null && streamType.isNotEmpty) 'stream_type': streamType,
      },
    );
    return StreamModel.fromJson(response.data!);
  }

  @override
  Future<StreamEntity> getStream(String streamId) async {
    final response = await apiClient.get<Map<String, dynamic>>('/streams/$streamId');
    return StreamModel.fromJson(response.data!);
  }

  @override
  Future<StreamEntity> startStream({required String streamId, required String hostKey}) async {
    final response = await apiClient.patch<Map<String, dynamic>>(
      '/streams/$streamId/start',
      headers: {'X-Host-Key': hostKey},
    );
    return StreamModel.fromJson(response.data!);
  }

  @override
  Future<StreamEntity> endStream({required String streamId, required String hostKey}) async {
    final response = await apiClient.patch<Map<String, dynamic>>(
      '/streams/$streamId/end',
      headers: {'X-Host-Key': hostKey},
    );
    return StreamModel.fromJson(response.data!);
  }
}
