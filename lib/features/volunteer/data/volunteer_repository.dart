import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/api/api_client.dart';
import 'package:mobile/core/error/api_exception.dart';
import 'package:mobile/features/volunteer/domain/models/volunteer_application.dart';
import 'package:mobile/features/volunteer/domain/models/volunteer_role.dart';
import 'package:mobile/features/volunteer/domain/models/volunteer_shift.dart';

final volunteerRepositoryProvider = Provider<VolunteerRepository>(
  (ref) => VolunteerRepository(ref.read(apiClientProvider)),
);

class VolunteerRepository {
  const VolunteerRepository(this._dio);
  final Dio _dio;

  // participation-service: shifts and stats

  /// GET /participation/api/v1/volunteer/shifts/
  Future<List<VolunteerShift>> listMyShifts() async {
    try {
      final res = await _dio.get('/participation/api/v1/volunteer/shifts/');
      final raw = res.data['data'];
      final list = raw is List ? raw : [];
      return list
          .map((e) => VolunteerShift.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// GET /participation/api/v1/volunteer/events/{eventId}/stats/
  Future<CheckInStats> getEventStats(String eventId) async {
    try {
      final res = await _dio.get(
        '/participation/api/v1/volunteer/events/$eventId/stats/',
      );
      return CheckInStats.fromJson(
        unwrapData(res.data as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  // management-service: roles and applications

  /// POST /volunteer/api/v1/volunteers/roles/
  Future<VolunteerRole> createRole({
    required String eventId,
    required String name,
    String description = '',
    int capacity = 1,
    String? organizationId,
  }) async {
    try {
      final body = <String, dynamic>{
        'event_id': eventId,
        'name': name,
        'description': description,
        'capacity': capacity,
        if (organizationId != null) 'organization_id': organizationId,
      };
      final res = await _dio.post(
        '/volunteer/api/v1/volunteers/roles/',
        data: body,
      );
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return VolunteerRole.fromJson(rawData);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// POST /volunteer/api/v1/volunteers/roles/{roleId}/apply/
  ///
  /// [skills] is the list of selected skill names to send alongside the application.
  /// [availableDays] is a map of weekday index (0=Mon) to selected bool.
  /// [timeSlot] is 0=mornings, 1=afternoons, 2=evenings.
  Future<VolunteerApplication> applyToRole({
    required String roleId,
    required String eventId,
    List<String> skills = const [],
    Map<int, bool> availableDays = const {},
    int timeSlot = 2,
  }) async {
    const dayLabels = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const timeLabels = ['mornings', 'afternoons', 'evenings'];

    // build the list of selected day names
    final selectedDays = availableDays.entries
        .where((e) => e.value)
        .map((e) => dayLabels[e.key])
        .toList();

    // encode skills and availability as plain text; backend ignores unknown
    // fields since ApplySerializer only requires event_id
    final notes = [
      if (skills.isNotEmpty) 'Skills: ${skills.join(", ")}',
      if (selectedDays.isNotEmpty) 'Available: ${selectedDays.join(", ")}',
      'Time preference: ${timeLabels[timeSlot]}',
    ].join(' | ');

    try {
      final res = await _dio.post(
        '/volunteer/api/v1/volunteers/roles/$roleId/apply/',
        data: {
          'event_id': eventId,
          // extra meta for future backend support; currently ignored server-side
          'skills': skills,
          'available_days': selectedDays,
          'time_preference': timeLabels[timeSlot],
          'notes': notes,
        },
      );
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return VolunteerApplication.fromJson(rawData);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// GET /volunteer/api/v1/volunteers/roles/{roleId}/applications/
  Future<List<VolunteerApplication>> listRoleApplications(String roleId) async {
    try {
      final res = await _dio.get(
        '/volunteer/api/v1/volunteers/roles/$roleId/applications/',
      );
      final raw = res.data['data'];
      final list = raw is List ? raw : [];
      return list
          .map((e) => VolunteerApplication.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// POST /volunteer/api/v1/volunteers/applications/{applicationId}/approve/
  Future<VolunteerApplication> approveApplication(String applicationId) async {
    try {
      final res = await _dio.post(
        '/volunteer/api/v1/volunteers/applications/$applicationId/approve/',
      );
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return VolunteerApplication.fromJson(rawData);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// POST /volunteer/api/v1/volunteers/applications/{applicationId}/reject/
  Future<VolunteerApplication> rejectApplication(String applicationId) async {
    try {
      final res = await _dio.post(
        '/volunteer/api/v1/volunteers/applications/$applicationId/reject/',
      );
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return VolunteerApplication.fromJson(rawData);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }

  /// POST /volunteer/api/v1/volunteers/applications/{applicationId}/cancel/
  Future<VolunteerApplication> cancelApplication(String applicationId) async {
    try {
      final res = await _dio.post(
        '/volunteer/api/v1/volunteers/applications/$applicationId/cancel/',
      );
      final rawData = res.data['data'];
      if (rawData is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format');
      }
      return VolunteerApplication.fromJson(rawData);
    } on DioException catch (e) {
      throwApiException(e);
    }
  }
}
