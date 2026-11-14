import 'dart:convert';
import 'package:http/http.dart' as http;

import 'api_service.dart';
import 'auth_service.dart';
import '../models/izin_tamu_data.dart';

class IzinTamuService {
  static const _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    if (token == null) throw const SesiBerakhirException();
    return {..._headers, 'Authorization': 'Bearer $token'};
  }

  /// Ambil daftar izin tamu. Opsional filter per [vehicleId].
  static Future<List<IzinTamuItem>> getList({int? vehicleId}) async {
    final headers = await _authHeaders();
    final uri = Uri.parse(ApiService.izinTamu).replace(
      queryParameters: vehicleId != null
          ? {'vehicle_id': vehicleId.toString()}
          : null,
    );

    final res = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 20));

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw const SesiBerakhirException();
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      final data = body['data'];
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(IzinTamuItem.fromJson)
            .toList();
      }
      return [];
    }

    throw Exception(body['message']?.toString() ?? 'Gagal memuat daftar izin tamu.');
  }

  /// Buat izin tamu baru.
  static Future<IzinTamuItem> create({
    required int vehicleId,
    required String guestName,
    required String guestPhone,
    required DateTime validFrom,
    required DateTime validUntil,
  }) async {
    final headers = await _authHeaders();

    final res = await http
        .post(
          Uri.parse(ApiService.izinTamu),
          headers: headers,
          body: jsonEncode({
            'vehicle_id': vehicleId,
            'guest_name': guestName,
            'guest_phone': guestPhone,
            'valid_from': validFrom.toIso8601String(),
            'valid_until': validUntil.toIso8601String(),
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw const SesiBerakhirException();
    }

    final body = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = body['data'];
      if (data is Map<String, dynamic>) {
        return IzinTamuItem.fromJson(data);
      }
      // Kalau server return root langsung
      return IzinTamuItem.fromJson(body);
    }

    throw Exception(body['message']?.toString() ?? 'Gagal membuat izin tamu.');
  }

  /// Batalkan izin tamu berdasarkan [id].
  static Future<void> cancel(int id) async {
    final headers = await _authHeaders();

    final res = await http
        .delete(
          Uri.parse(ApiService.izinTamuItem(id)),
          headers: headers,
        )
        .timeout(const Duration(seconds: 20));

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw const SesiBerakhirException();
    }

    if (res.statusCode == 200 || res.statusCode == 204) return;

    final body = jsonDecode(res.body) as Map<String, dynamic>;
    throw Exception(body['message']?.toString() ?? 'Gagal membatalkan izin tamu.');
  }
}
