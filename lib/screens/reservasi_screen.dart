// lib/screens/reservasi_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/silabat_colors.dart';
import 'add_reservasi_screen.dart';

class ReservasiScreen extends StatefulWidget {
  const ReservasiScreen({super.key});
  @override
  State<ReservasiScreen> createState() => _ReservasiScreenState();
}

class _ReservasiScreenState extends State<ReservasiScreen> {
  final reservasiRef = FirebaseFirestore.instance.collection('reservasi');

  String _formatDynamic(dynamic raw) {
    if (raw == null) return '-';
    try {
      if (raw is Timestamp)
        return DateFormat.yMMMMd().add_jm().format(raw.toDate());
      if (raw is DateTime) return DateFormat.yMMMMd().add_jm().format(raw);
      if (raw is String) {
        final dt = DateTime.tryParse(raw);
        if (dt != null) return DateFormat.yMMMMd().add_jm().format(dt);
        return raw;
      }
      return raw.toString();
    } catch (_) {
      return raw.toString();
    }
  }

  Future<void> _confirmAndDelete(String docId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Reservasi'),
        content: const Text('Yakin ingin menghapus reservasi ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                  foregroundColor: Colors.lightBlue),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(
                  foregroundColor: Colors.lightBlue),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await reservasiRef.doc(docId).delete();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Reservasi dihapus')));
    } catch (e) {
      if (!mounted) return;
      showDialog(
          context: context,
          builder: (_) => AlertDialog(
                  title: const Text('Error'),
                  content: Text('Gagal hapus: $e'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('OK'))
                  ]));
    }
  }

  Future<void> _openEdit(Map<String, dynamic> data, String docId) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) =>
            AddReservasiScreen(existingId: docId, existingData: data)));
    if (changed == true && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Reservasi diperbarui')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final stream =
        reservasiRef.orderBy('createdAt', descending: true).snapshots();

    return Scaffold(
      backgroundColor: SilabatColors.pageBg,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [
            Icon(Icons.calendar_today, size: 28),
            SizedBox(width: 10),
            Text('Daftar Reservasi',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700))
          ]),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: stream,
              builder: (context, snap) {
                if (snap.hasError)
                  return Center(child: Text('Gagal memuat: ${snap.error}'));
                if (snap.connectionState == ConnectionState.waiting)
                  return Center(
                      child: CircularProgressIndicator(
                          color: SilabatColors.primary));
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty)
                  return const Center(child: Text('Belum ada reservasi.'));

                return ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final doc = docs[i];
                    final data = doc.data() as Map<String, dynamic>;
                    final nama = (data['nama'] ?? '').toString();
                    final lap = (data['lapanganName'] ?? data['lapangan'] ?? '')
                        .toString();
                    final img = (data['lapanganImage'] ?? '').toString();
                    final startRaw = data['start'] ?? data['tanggal'];
                    final endRaw = data['end'] ??
                        data['tanggal_selesai'] ??
                        data['tanggal_end'];
                    final startStr = _formatDynamic(startRaw);
                    final endStr = _formatDynamic(endRaw);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: const Offset(0, 4))
                          ],
                          border: Border(
                              top: BorderSide(
                                  color: SilabatColors.cardBorder, width: 2)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: img.startsWith('http')
                                ? Image.network(img,
                                    width: 55, height: 55, fit: BoxFit.cover)
                                : Container(
                                    width: 55,
                                    height: 55,
                                    color: SilabatColors.avatarBg,
                                    child: Icon(Icons.calendar_today,
                                        color: SilabatColors.primary,
                                        size: 28)),
                          ),
                          title: Text(nama,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: SilabatColors.textSecondary)),
                          subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text('Lapangan: $lap',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: SilabatColors.textSecondary)),
                                const SizedBox(height: 2),
                                Text('Mulai: $startStr',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: SilabatColors.textSecondary)),
                                Text('Selesai: $endStr',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: SilabatColors.textSecondary)),
                              ]),
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) {
                              if (v == 'edit')
                                _openEdit(data, doc.id);
                              else if (v == 'delete') _confirmAndDelete(doc.id);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                  value: 'delete', child: Text('Hapus')),
                            ],
                            icon: Icon(Icons.more_vert,
                                color: SilabatColors.textSecondary),
                          ),
                          onTap: () => _openEdit(data, doc.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: SilabatColors.avatarBg,
        onPressed: () async {
          final res = await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AddReservasiScreen()));
          if (res == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reservasi dibuat')));
          }
        },
        child: Icon(Icons.add, color: SilabatColors.primary),
      ),
    );
  }
}
