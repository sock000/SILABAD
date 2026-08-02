// lib/screens/home_nav.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/silabad_drawer.dart';
import '../theme/silabat_colors.dart';
import 'lapangan_screen.dart';
import 'reservasi_screen.dart';
import 'turnamen_screen.dart';
import 'transaksi_screen.dart'; // import screen baru
import '../pages/dashboard_page.dart'; // import dashboard
import 'add_lapangan_screen.dart';
import 'add_reservasi_screen.dart';
import 'add_turnamen_screen.dart';

class HomeNav extends StatefulWidget {
  const HomeNav({super.key});
  @override
  State<HomeNav> createState() => _HomeNavState();
}

class _HomeNavState extends State<HomeNav> {
  // Ubah default ke DashboardPage jika diinginkan, atau tetap Lapangan
  SilabadMenu _current = SilabadMenu.lapangan;
  bool _sidebarVisible = true;

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  Widget _buildPage() {
    switch (_current) {
      case SilabadMenu.lapangan:
        return const LapanganScreen(); // Atau DashboardPage() jika ingin dashboard jadi home
      case SilabadMenu.reservasi:
        return const ReservasiScreen();
      case SilabadMenu.transaksi:
        return const TransaksiScreen(); // Navigasi ke Transaksi
      case SilabadMenu.turnamen:
        return const TurnamenScreen();
      case SilabadMenu.profil:
        return const DashboardPage(); // Saya pasang DashboardPage di menu Profil atau buat menu Dashboard sendiri
      case SilabadMenu.keluar:
        return const Center(child: CircularProgressIndicator());
    }
  }

  // Helper untuk tombol tambah
  bool get _showAdd =>
      _current == SilabadMenu.lapangan ||
      _current == SilabadMenu.reservasi ||
      _current == SilabadMenu.turnamen;

  Future<void> _openAdd() async {
    Widget page;
    if (_current == SilabadMenu.lapangan) {
      page = const AddLapanganScreen();
    } else if (_current == SilabadMenu.reservasi) {
      page = const AddReservasiScreen();
    } else {
      page = const AddTurnamenScreen();
    }
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width >= 900;
    const double sidebarWidth = 250.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("SILABAT"),
        backgroundColor: SilabatColors.primary,
        leading: isWide
            ? null
            : Builder(builder: (ctx) => IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(ctx).openDrawer())),
        actions: [
          if (isWide && _showAdd)
            IconButton(icon: const Icon(Icons.add), onPressed: _openAdd),
          if (isWide)
            IconButton(
              icon: Icon(_sidebarVisible ? Icons.chevron_left : Icons.chevron_right),
              onPressed: () => setState(() => _sidebarVisible = !_sidebarVisible),
            ),
        ],
      ),
      drawer: isWide
          ? null
          : Drawer(
              child: SilabadDrawer(
                  selected: _current,
                  onSelected: (m) {
                    Navigator.pop(context);
                    setState(() => _current = m);
                  },
                  onLogout: _logout)),
      body: Row(
        children: [
          if (isWide)
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              width: _sidebarVisible ? sidebarWidth : 0.0,
              child: _sidebarVisible
                  ? SilabadDrawer(
                      selected: _current,
                      onSelected: (m) => setState(() => _current = m),
                      onLogout: _logout)
                  : null,
            ),
          Expanded(child: _buildPage()),
        ],
      ),
      floatingActionButton: !isWide && _showAdd
          ? FloatingActionButton(
              backgroundColor: SilabatColors.primary,
              onPressed: _openAdd,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}