// lib/widgets/silabad_drawer.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../theme/silabat_colors.dart';

// Tambahkan 'transaksi' ke enum
enum SilabadMenu { lapangan, reservasi, turnamen, transaksi, profil, keluar }

class SilabadDrawer extends StatelessWidget {
  final SilabadMenu selected;
  final ValueChanged<SilabadMenu> onSelected;
  final String nama;
  final String email;
  final String? headerImageUrl;
  final Uint8List? headerImageBytes;
  final VoidCallback? onLogout;

  const SilabadDrawer({
    super.key,
    required this.selected,
    required this.onSelected,
    this.nama = 'Admin',
    this.email = 'admin@admin.com',
    this.headerImageUrl,
    this.headerImageBytes,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context),
              const SizedBox(height: 8),
              _tile(context, Icons.sports_tennis, 'Lapangan', SilabadMenu.lapangan),
              _tile(context, Icons.calendar_month, 'Reservasi', SilabadMenu.reservasi),
              // Menu Transaksi Baru
              _tile(context, Icons.attach_money, 'Transaksi', SilabadMenu.transaksi),
              _tile(context, Icons.emoji_events, 'Turnamen', SilabadMenu.turnamen),
              Divider(
                  color: SilabatColors.cardBorder.withOpacity(0.6),
                  height: 28,
                  thickness: 1),
              _tile(context, Icons.person, 'Profil', SilabadMenu.profil),
              const Spacer(),
              ListTile(
                leading: Icon(Icons.logout, color: SilabatColors.iconSecondary),
                title: Text('Keluar',
                    style: TextStyle(color: SilabatColors.textSecondary)),
                onTap: () {
                  if (onLogout != null) onLogout!();
                  onSelected(SilabadMenu.keluar);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: SilabatColors.avatarBg.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildHeaderImageWidget(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nama,
                    style: TextStyle(
                        color: SilabatColors.textSecondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
                const SizedBox(height: 4),
                Text(email,
                    style: TextStyle(
                        color: SilabatColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderImageWidget() {
    if (headerImageBytes != null) {
      return Image.memory(headerImageBytes!, fit: BoxFit.cover);
    }
    if (headerImageUrl != null && headerImageUrl!.startsWith('http')) {
      return Image.network(headerImageUrl!, fit: BoxFit.cover);
    }
    return _fallbackIcon();
  }

  Widget _fallbackIcon() {
    return Container(
      color: Colors.transparent,
      alignment: Alignment.center,
      child: Icon(Icons.person, color: SilabatColors.primary, size: 36),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String text, SilabadMenu menu) {
    final active = selected == menu;
    final tileBg = active
        ? SilabatColors.primary.withOpacity(0.20)
        : Colors.transparent;
    final iconColor =
        active ? SilabatColors.iconPrimary : SilabatColors.iconSecondary;
    final textColor =
        active ? SilabatColors.textPrimary : SilabatColors.textSecondary;
    return Material(
      color: tileBg,
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(text,
            style: TextStyle(
                color: textColor,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
        selected: active,
        onTap: () => onSelected(menu),
      ),
    );
  }
}