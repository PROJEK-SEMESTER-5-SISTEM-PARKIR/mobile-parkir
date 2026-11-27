import 'package:flutter/material.dart';

import 'akun_screen.dart';
import 'dashboard_screen.dart';
import 'notifikasi_screen.dart';
import 'riwayat_screen.dart';
import '../services/global_notif_service.dart';

/// Warna mengikuti web ParkVisi (sama dengan layar login dan beranda).
class _Warna {
  static const navy = Color(0xFF0B1D33);
  static const tealSoft = Color(0xFFD9F5F0);
  static const paper = Color(0xFFF4F6F8);
  static const muted = Color(0xFF5B6B7A);
  static const amber = Color(0xFFFFB100);
  static const merah = Color(0xFFB42318);
}

/// Kerangka utama setelah login: bottom bar dengan 4 tab.
/// Tab Beranda memakai DashboardScreen yang sudah ada.
class MainShell extends StatefulWidget {
  final Map<String, dynamic> user;
  const MainShell({super.key, required this.user});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  int _pendingCount = 0;

  late final List<Widget> _tabs = [
    DashboardScreen(user: widget.user),
    const RiwayatScreen(),
    const NotifikasiScreen(),
    const AkunScreen(),
  ];

  void _onPendingCountChange(int count) {
    if (mounted && count != _pendingCount) {
      setState(() => _pendingCount = count);
    }
  }

  @override
  void initState() {
    super.initState();
    // Mulai polling global — jalan di semua layar
    GlobalNotifService.instance.addListener(_onPendingCountChange);
    GlobalNotifService.instance.start();
  }

  @override
  void dispose() {
    GlobalNotifService.instance.removeListener(_onPendingCountChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _Warna.paper,
      // IndexedStack menjaga isi tiap tab tetap hidup saat pindah tab
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: _BarBawah(
        index: _index,
        pendingCount: _pendingCount,
        onPilih: (i) => setState(() => _index = i),
      ),
    );
  }
}

// ───────────────────────────── Bottom bar ─────────────────────────────

class _BarBawah extends StatelessWidget {
  final int index;
  final int pendingCount;
  final ValueChanged<int> onPilih;
  const _BarBawah({required this.index, required this.pendingCount, required this.onPilih});

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.vertical(top: Radius.circular(24));

    // Icon notifikasi dengan badge merah jika ada pending
    Widget notifIcon(bool aktif) => Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(aktif ? Icons.notifications_rounded : Icons.notifications_outlined),
            if (pendingCount > 0)
              Positioned(
                top: -4,
                right: -6,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Color(0xFFB42318),
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: Text(
                    pendingCount > 9 ? '9+' : '$pendingCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A0B1D33),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        // Gaya hanya berlaku untuk bar ini, tidak memengaruhi layar lain.
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 66,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            indicatorColor: _Warna.tealSoft,
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final aktif = states.contains(WidgetState.selected);
              return TextStyle(
                fontSize: 12,
                fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                color: aktif ? _Warna.navy : _Warna.muted,
              );
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final aktif = states.contains(WidgetState.selected);
              return IconThemeData(
                size: 24,
                color: aktif ? _Warna.navy : _Warna.muted,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: onPilih,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Beranda',
              ),
              const NavigationDestination(
                icon: Icon(Icons.history),
                selectedIcon: Icon(Icons.history_rounded),
                label: 'Riwayat',
              ),
              NavigationDestination(
                icon: notifIcon(false),
                selectedIcon: notifIcon(true),
                label: 'Notifikasi',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Akun',
              ),
            ],
          ),
        ),
      ),
    );
  }
}