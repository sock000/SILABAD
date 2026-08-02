// lib/screens/lapangan_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/silabat_colors.dart';
import 'add_lapangan_screen.dart';

class LapanganScreen extends StatefulWidget {
  const LapanganScreen({super.key});
  @override
  State<LapanganScreen> createState() => _LapanganScreenState();
}

class _LapanganScreenState extends State<LapanganScreen> {
  final CollectionReference lapanganRef =
      FirebaseFirestore.instance.collection('lapangan');

  Future<bool?> _editLapanganDialog(BuildContext context, String id,
      String currentNama, String currentKeterangan, String currentImage) async {
    final namaCtrl = TextEditingController(text: currentNama);
    final ketCtrl = TextEditingController(text: currentKeterangan);
    final res = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Lapangan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: namaCtrl,
                cursorColor: Colors.lightBlue,
                decoration: const InputDecoration(labelText: 'Nama', focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.lightBlue)), floatingLabelStyle: TextStyle(color: Colors.black))),
            const SizedBox(height: 8),
            TextField(
                controller: ketCtrl,
                cursorColor: Colors.lightBlue,
                decoration: const InputDecoration(labelText: 'Keterangan', focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.lightBlue)), floatingLabelStyle: TextStyle(color: Colors.black))),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              style: TextButton.styleFrom(
                  foregroundColor: Colors.lightBlue),
              child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              final newNama = namaCtrl.text.trim();
              final newKet = ketCtrl.text.trim();
              if (newNama.isEmpty) {
                // simple validation
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama tidak boleh kosong')));
                return;
              }
              try {
                await lapanganRef
                    .doc(id)
                    .update({'nama': newNama, 'keterangan': newKet});
                Navigator.pop(context, true);
              } catch (e) {
                if (!mounted) return;
                showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                            title: const Text('Error'),
                            content: Text('Gagal update: $e'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('OK'))
                            ]));
              }
            },
            style: TextButton.styleFrom(
                foregroundColor: Colors.lightBlue),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    return res;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SilabatColors.pageBg,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [
            Icon(Icons.sports_tennis, size: 28),
            SizedBox(width: 10),
            Text('Daftar Lapangan',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700))
          ]),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: lapanganRef.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Terjadi error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                      child: CircularProgressIndicator(
                          color: SilabatColors.primary));
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty)
                  return const Center(child: Text('Belum ada lapangan'));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final nama = (data['nama'] ?? '').toString();
                    final imageUrl = (data['imageUrl'] ?? '').toString();
                    final keterangan = (data['keterangan'] ?? '').toString();

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          // jangan pakai const karena kita memakai value non-const di border
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                                offset: const Offset(0, 4)),
                          ],
                          border: Border(
                              top: BorderSide(
                                  color: SilabatColors.cardBorder, width: 2)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imageUrl.startsWith('http')
                                ? Image.network(imageUrl,
                                    width: 55, height: 55, fit: BoxFit.cover)
                                : Container(
                                    width: 55,
                                    height: 55,
                                    color: SilabatColors.avatarBg,
                                    child: Icon(Icons.sports_tennis,
                                        color: SilabatColors.primary)),
                          ),
                          title: Text(nama,
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: SilabatColors.textSecondary)),
                          subtitle: keterangan.isNotEmpty
                              ? Text(keterangan,
                                  style: TextStyle(
                                      color: SilabatColors.textSecondary))
                              : null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  icon: Icon(Icons.edit,
                                      color: SilabatColors.textSecondary),
                                  onPressed: () async {
                                    final changed = await _editLapanganDialog(
                                        context,
                                        doc.id,
                                        nama,
                                        keterangan,
                                        imageUrl);
                                    if (changed == true && mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content:
                                                  Text('Lapangan diperbarui')));
                                    }
                                  }),
                              IconButton(
                                  icon: Icon(Icons.delete,
                                      color: SilabatColors.textSecondary),
                                  onPressed: () async {
                                    final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text('Hapus Lapangan'),
                                        content: const Text(
                                            'Yakin ingin menghapus lapangan ini?'),
                                        actions: [
                                          TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              style: TextButton.styleFrom(
                                                  foregroundColor: Colors.lightBlue),
                                              child: const Text('Batal')),
                                          TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              style: TextButton.styleFrom(
                                                  foregroundColor: Colors.lightBlue),
                                              child: const Text('Hapus')),
                                        ],
                                      ),
                                    );
                                    if (ok == true) {
                                      try {
                                        await lapanganRef.doc(doc.id).delete();
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(const SnackBar(
                                                content:
                                                    Text('Lapangan dihapus')));
                                      } catch (e) {
                                        if (!mounted) return;
                                        showDialog(
                                            context: context,
                                            builder: (_) => AlertDialog(
                                                    title: const Text('Error'),
                                                    content:
                                                        Text('Gagal hapus: $e'),
                                                    actions: [
                                                      TextButton(
                                                          onPressed: () =>
                                                              Navigator.of(
                                                                      context)
                                                                  .pop(),
                                                          child:
                                                              const Text('OK'))
                                                    ]));
                                      }
                                    }
                                  }),
                            ],
                          ),
                          onTap: () {},
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          )
        ]),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: SilabatColors.avatarBg,
        onPressed: () async {
          final result = await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AddLapanganScreen()));
          if (result == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Lapangan ditambahkan')));
          }
        },
        child: Icon(Icons.add, color: SilabatColors.primary),
      ),
    );
  }
}
