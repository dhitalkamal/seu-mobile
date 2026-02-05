import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/core/api/api_client.dart';
import 'package:sansaar_mobile/features/volunteer/domain/models/volunteer_shift.dart';

final volunteerRepositoryProvider = Provider<VolunteerRepository>(
  (ref) => VolunteerRepository(ref.read(apiClientProvider)),
);

class VolunteerRepository {
  const VolunteerRepository(this._dio);
  final Dio _dio;

  Future<List<VolunteerShift>> listMyShifts() async {
    try {
      final res = await _dio.get('/participation/api/v1/volunteer/shifts/');
      final raw = res.data['data'];
      final list = raw is List ? raw : [];
      return list.map((e) => VolunteerShift.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  Future<CheckInStats> getEventStats(String eventId) async {
    try {
      final res = await _dio.get('/participation/api/v1/volunteer/events/$eventId/stats/');
      return CheckInStats.fromJson(unwrapData(res.data as Map<String, dynamic>));
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// Apply to a volunteer role. Returns the created application data.
  Future<Map<String, dynamic>> applyToRole(String roleId) async {
    try {
      final res = await _dio.post(
        '/volunteer/api/v1/volunteers/roles/$roleId/apply/',
      );
      return res.data['data'] as Map<String, dynamic>? ?? {};
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
