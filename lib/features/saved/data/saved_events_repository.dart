import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/api/api_client.dart';

final savedEventsRepositoryProvider = Provider<SavedEventsRepository>(
  (ref) => SavedEventsRepository(ref.read(apiClientProvider)),
);

class SavedEventsRepository {
  const SavedEventsRepository(this._dio);
  final Dio _dio;

  Future<List<String>> listSavedEventIds() async {
    try {
      final r = await _dio.get('/participation/api/v1/saved-events/');
      final data = (r.data['data'] ?? r.data) as List;
      return data.map((e) => e['event_id'].toString()).toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> saveEvent(String eventId) async {
    try {
      await _dio.post(
        '/participation/api/v1/saved-events/',
        data: {'event_id': eventId},
      );
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<void> unsaveEvent(String eventId) async {
    try {
      await _dio.delete('/participation/api/v1/saved-events/$eventId/');
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
