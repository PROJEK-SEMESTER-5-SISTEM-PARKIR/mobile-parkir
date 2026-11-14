import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/izin_tamu_data.dart';
import '../services/izin_tamu_service.dart';
import '../services/auth_service.dart';

class _Warna {
  static const navy = Color(0xFF0B1D33);
  static const navy2 = Color(0xFF132A47);
  static const teal = Color(0xFF00C2A8);
  static const amber = Color(0xFFFFB100);
  static const paper = Color(0xFFF8FAFC);
  static const garis = Color(0xFFE2E8F0);
  static const muted = Color(0xFF5B6B7A);
  static const merah = Color(0xFFB42318);
  static const hijau = Color(0xFF16A34A);
}

final _fmtTanggal = DateFormat('d MMM yyyy, HH.mm', 'id');

String _format(DateTime d) => _fmtTanggal.format(d);

class DaftarIzinTamuScreen extends StatefulWidget {
  /// Opsional: filter hanya untuk kendaraan tertentu.
  final int? vehicleId;

  const DaftarIzinTamuScreen({super.key, this.vehicleId});

  @override
  State<DaftarIzinTamuScreen> createState() => _DaftarIzinTamuScreenState();
}

class _DaftarIzinTamuScreenState extends State<DaftarIzinTamuScreen> {
  List<IzinTamuItem> _daftar = [];
  bool _memuat = true;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      final list = await IzinTamuService.getList(vehicleId: widget.vehicleId);
      if (mounted) setState(() => _daftar = list);
    } on SesiBerakhirException catch (e) {
      if (mounted) setState(() => _galat = e.toString());
    } catch (e) {
      if (mounted) {
        setState(() =>
            _galat = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _batalkan(IzinTamuItem item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Batalkan Izin?',
          style: TextStyle(
              color: _Warna.navy, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Izin akses untuk ${item.guestName} (${item.plat}) akan dibatalkan. '
          'Tamu tidak lagi bisa masuk dengan izin ini.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Tidak'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _Warna.merah,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await IzinTamuService.cancel(item.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Izin untuk ${item.guestName} telah dibatalkan.'),
          backgroundColor: _Warna.hijau,
        ),
      );
      _muat();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: _Warna.merah,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final atas = MediaQuery.of(context).padding.top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _Warna.paper,
        body: RefreshIndicator(
          color: _Warna.teal,
          onRefresh: _muat,
          child: CustomScrollView(
            slivers: [
              // ── Header ──
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(16, atas + 10, 16, 24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_Warna.navy, _Warna.navy2],
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(36),
                    ),
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0x1AFFFFFF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_left,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Riwayat Izin Tamu',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      // Tombol refresh
                      InkWell(
                        onTap: _muat,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0x1AFFFFFF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.refresh,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Konten ──
              if (_memuat)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: _Warna.teal),
                  ),
                )
              else if (_galat != null)
                SliverFillRemaining(
                  child: _EmptyState(
                    ikon: Icons.wifi_off_outlined,
                    judul: 'Gagal Memuat',
                    sub: _galat!,
                    warnaIkon: _Warna.merah,
                  ),
                )
              else if (_daftar.isEmpty)
                const SliverFillRemaining(
                  child: _EmptyState(
                    ikon: Icons.policy_outlined,
                    judul: 'Belum Ada Izin Tamu',
                    sub: 'Izin akses yang kamu buat akan muncul di sini.',
                    warnaIkon: _Warna.muted,
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    20 + MediaQuery.of(context).padding.bottom,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _KartuIzin(
                        item: _daftar[i],
                        onBatalkan: () => _batalkan(_daftar[i]),
                      ),
                      childCount: _daftar.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Kartu izin tamu ──────────────────────────────────────────────────────────

class _KartuIzin extends StatelessWidget {
  final IzinTamuItem item;
  final VoidCallback onBatalkan;

  const _KartuIzin({required this.item, required this.onBatalkan});

  @override
  Widget build(BuildContext context) {
    final bisa = _bisaDibatalkan(item);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _Warna.garis),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris atas: nama tamu + badge status
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.guestName,
                    style: const TextStyle(
                      color: _Warna.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _BadgeStatus(status: item.status),
              ],
            ),
            const SizedBox(height: 4),
            // No HP tamu
            Row(
              children: [
                const Icon(Icons.phone_outlined,
                    size: 13, color: _Warna.muted),
                const SizedBox(width: 4),
                Text(
                  item.guestPhone,
                  style: const TextStyle(
                      color: _Warna.muted, fontSize: 12),
                ),
              ],
            ),
            const Divider(height: 20, color: Color(0xFFF1F5F9)),

            // Plat kendaraan
            Row(
              children: [
                const Icon(Icons.directions_car_outlined,
                    size: 14, color: _Warna.teal),
                const SizedBox(width: 6),
                Text(
                  item.plat.isNotEmpty ? item.plat : '-',
                  style: const TextStyle(
                    color: _Warna.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                if (item.jenisKendaraan.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Text(
                    '• ${item.jenisKendaraan}',
                    style: const TextStyle(
                        color: _Warna.muted, fontSize: 12),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),

            // Rentang waktu
            _InfoBaris(
              ikon: Icons.schedule_outlined,
              teks:
                  '${_format(item.validFrom)}  →  ${_format(item.validUntil)}',
            ),
            const SizedBox(height: 10),

            // Indikator masuk / keluar
            Row(
              children: [
                _IndikatorAkses(
                  label: 'Masuk',
                  aktif: item.usedEntry,
                  ikon: Icons.login,
                ),
                const SizedBox(width: 12),
                _IndikatorAkses(
                  label: 'Keluar',
                  aktif: item.usedExit,
                  ikon: Icons.logout,
                ),
                const Spacer(),
                if (bisa)
                  TextButton.icon(
                    onPressed: onBatalkan,
                    style: TextButton.styleFrom(
                      foregroundColor: _Warna.merah,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: _Warna.merah),
                      ),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 15),
                    label: const Text(
                      'Batalkan',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Tombol batalkan tampil jika:
  /// - status aktif DAN belum pernah masuk, ATAU
  /// - sudah masuk DAN sudah keluar (izin selesai dipakai tapi masih aktif)
  static bool _bisaDibatalkan(IzinTamuItem item) {
    if (item.status != 'aktif') return false;
    if (!item.usedEntry) return true; // belum pernah masuk
    if (item.usedEntry && item.usedExit) return true; // sudah selesai
    return false; // sedang di dalam, tidak boleh dibatalkan
  }
}

// ── Widget pembantu ──────────────────────────────────────────────────────────

class _BadgeStatus extends StatelessWidget {
  final String status;
  const _BadgeStatus({required this.status});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final String label;

    switch (status) {
      case 'aktif':
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF16A34A);
        label = 'Aktif';
        break;
      case 'kedaluwarsa':
        bg = const Color(0xFFF1F5F9);
        fg = _Warna.muted;
        label = 'Kedaluwarsa';
        break;
      default: // dibatalkan
        bg = const Color(0xFFFEE2E2);
        fg = _Warna.merah;
        label = 'Dibatalkan';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: fg, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _IndikatorAkses extends StatelessWidget {
  final String label;
  final bool aktif;
  final IconData ikon;

  const _IndikatorAkses({
    required this.label,
    required this.aktif,
    required this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    final Color warna = aktif ? _Warna.hijau : _Warna.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(aktif ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 14, color: warna),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
              color: warna, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _InfoBaris extends StatelessWidget {
  final IconData ikon;
  final String teks;

  const _InfoBaris({required this.ikon, required this.teks});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(ikon, size: 14, color: _Warna.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(color: _Warna.muted, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String sub;
  final Color warnaIkon;

  const _EmptyState({
    required this.ikon,
    required this.judul,
    required this.sub,
    required this.warnaIkon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 64, color: warnaIkon.withOpacity(0.4)),
            const SizedBox(height: 16),
            Text(
              judul,
              style: const TextStyle(
                color: _Warna.navy,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _Warna.muted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
