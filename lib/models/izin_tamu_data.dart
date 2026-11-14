/// Model data izin akses tamu dari endpoint `/api/izin-tamu`.
class IzinTamuItem {
  final int id;
  final int vehicleId;
  final String plat;
  final String jenisKendaraan;
  final String guestName;
  final String guestPhone;
  final DateTime validFrom;
  final DateTime validUntil;
  final bool isActive;
  final bool usedEntry;
  final bool usedExit;

  /// Status teks dari server: `'aktif'`, `'kedaluwarsa'`, atau `'dibatalkan'`.
  final String status;

  const IzinTamuItem({
    required this.id,
    required this.vehicleId,
    required this.plat,
    required this.jenisKendaraan,
    required this.guestName,
    required this.guestPhone,
    required this.validFrom,
    required this.validUntil,
    required this.isActive,
    required this.usedEntry,
    required this.usedExit,
    required this.status,
  });

  /// Apakah izin ini masih berlaku saat ini.
  bool get isCurrentlyValid {
    final now = DateTime.now();
    return isActive && now.isAfter(validFrom) && now.isBefore(validUntil);
  }

  factory IzinTamuItem.fromJson(Map<String, dynamic> json) {
    // Backend mengirim vehicle sebagai nested object atau flat field.
    final vehicle = json['vehicle'];
    final String plat = vehicle is Map
        ? (vehicle['plat'] ?? vehicle['plate_number'] ?? '').toString()
        : (json['plat'] ?? '').toString();
    final String jenis = vehicle is Map
        ? (vehicle['jenis'] ?? vehicle['type'] ?? '').toString()
        : (json['jenis_kendaraan'] ?? '').toString();

    return IzinTamuItem(
      id: (json['id'] as num).toInt(),
      vehicleId: vehicle is Map
          ? (vehicle['id'] as num).toInt()
          : (json['vehicle_id'] as num).toInt(),
      plat: plat,
      jenisKendaraan: jenis,
      guestName: (json['guest_name'] ?? '').toString(),
      guestPhone: (json['guest_phone'] ?? '').toString(),
      validFrom: DateTime.parse(json['valid_from'].toString()).toLocal(),
      validUntil: DateTime.parse(json['valid_until'].toString()).toLocal(),
      isActive: _parseBool(json['is_active']),
      usedEntry: _parseBool(json['used_entry']),
      usedExit: _parseBool(json['used_exit']),
      status: (json['status'] ?? 'aktif').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicle_id': vehicleId,
        'plat': plat,
        'jenis_kendaraan': jenisKendaraan,
        'guest_name': guestName,
        'guest_phone': guestPhone,
        'valid_from': validFrom.toIso8601String(),
        'valid_until': validUntil.toIso8601String(),
        'is_active': isActive,
        'used_entry': usedEntry,
        'used_exit': usedExit,
        'status': status,
      };
}

bool _parseBool(dynamic v) {
  if (v is bool) return v;
  if (v is int) return v != 0;
  return false;
}
