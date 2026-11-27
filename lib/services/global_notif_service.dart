import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'notifikasi_service.dart';

/// Service polling global — jalan di semua layar, bukan hanya di NotifikasiScreen.
/// Dipanggil sekali dari main.dart atau AuthGate setelah login.
class GlobalNotifService {
  GlobalNotifService._();
  static final GlobalNotifService instance = GlobalNotifService._();

  Timer? _timer;
  final AudioPlayer _player = AudioPlayer();
  int _prevPendingCount = 0;
  bool _isFirstLoad = true;

  /// Listener yang dipanggil tiap ada perubahan jumlah pending.
  /// UI bisa subscribe ke sini untuk refresh tampilan.
  final List<void Function(int pendingCount)> _listeners = [];

  void addListener(void Function(int) fn) => _listeners.add(fn);
  void removeListener(void Function(int) fn) => _listeners.remove(fn);

  void _notify(int count) {
    for (final fn in _listeners) {
      fn(count);
    }
  }

  /// Mulai polling — aman dipanggil berkali-kali (idempotent).
  void start() {
    if (_timer != null) return; // sudah berjalan
    _poll(); // langsung poll pertama kali
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _poll());
  }

  /// Hentikan polling (saat logout).
  void stop() {
    _timer?.cancel();
    _timer = null;
    _prevPendingCount = 0;
    _isFirstLoad = true;
  }

  Future<void> _poll() async {
    try {
      final result = await NotifikasiService.fetch();
      final newCount = result.items.where((i) => i.needsAction).length;

      // Bunyikan alarm hanya jika ada PERTAMBAHAN notif baru (bukan load pertama)
      if (!_isFirstLoad && newCount > _prevPendingCount) {
        _bunyikanAlarm();
      }
      _isFirstLoad = false;
      _prevPendingCount = newCount;
      _notify(newCount);
    } catch (_) {
      // Abaikan error jaringan — tidak crash app
    }
  }

  Future<void> _bunyikanAlarm() async {
    try {
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 150));
      HapticFeedback.heavyImpact();
      await _player.stop();
      await _player.play(AssetSource('sounds/alarm_notif.wav'));
    } catch (_) {}
  }

  /// Paksa refresh manual (misalnya setelah respond).
  Future<void> refresh() => _poll();
}
