import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/features/events/domain/models/event.dart';

final eventsRepositoryProvider = Provider<EventsRepository>(
  (ref) => EventsRepository(ref.read(apiClientProvider)),
);

class EventsRepository {
  const EventsRepository(this._dio);
  final Dio _dio;

  Future<List<Event>> listPublicEvents({String? search, bool? isFree, bool? isOnline, String? organiserId}) async {
    try {
      final params = <String, dynamic>{};
      if (search != null && search.isNotEmpty) params["search"] = search;
      if (isFree != null) params["is_free"] = isFree;
      if (isOnline != null) params["is_online"] = isOnline;
      if (organiserId != null) params["organiser_id"] = organiserId;
      final res = await _dio.get("/event/api/v1/events/", queryParameters: params);
      final raw = res.data['data'];
      final results = (raw is List ? raw : (raw is Map ? raw['results'] ?? [] : [])) as List;
      return results.map((e) => Event.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<Event> getEvent(String id) async {
    try {
      final res = await _dio.get('/event/api/v1/events/$id/');
      final data = unwrapData(res.data as Map<String, dynamic>);
      return Event.fromJson(data);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<List<Event>> listMyEvents() async {
    try {
      final res = await _dio.get('/event/api/v1/events/my/');
      final raw = res.data['data'];
      final results = (raw is List ? raw : (raw is Map ? raw['results'] ?? [] : [])) as List;
      return results.map((e) => Event.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Submit a post-event review. [highlights] are tag strings like "Speakers", "Venue".
  Future<void> submitReview(
    String eventId,
    int rating,
    List<String> highlights,
    String note,
  ) async {
    try {
      await _dio.post(
        '/event/api/v1/events/$eventId/reviews/',
        data: {
          'rating': rating,
          'highlights': highlights,
          'note': note,
        },
      );
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
