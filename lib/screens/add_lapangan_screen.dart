import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/silabat_colors.dart';

class AddLapanganScreen extends StatefulWidget {
  const AddLapanganScreen({super.key});

  @override
  State<AddLapanganScreen> createState() => _AddLapanganScreenState();
}

class _AddLapanganScreenState extends State<AddLapanganScreen> {
  final TextEditingController _namaCtrl = TextEditingController();
  final TextEditingController _ketCtrl = TextEditingController();
  final CollectionReference lapanganRef =
      FirebaseFirestore.instance.collection('lapangan');

  bool _loading = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _ketCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final nama = _namaCtrl.text.trim();
    final keterangan = _ketCtrl.text.trim();
    if (nama.isEmpty) return _showError("Isi nama lapangan dulu");

    setState(() => _loading = true);

    try {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      await lapanganRef.doc(id).set({
        "nama": nama,
        "keterangan": keterangan,
        // no image required
        "imageUrl": "",
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      _showError("Gagal menyimpan: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Lapangan"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _namaCtrl,
              cursorColor: Colors.lightBlue,
              decoration: const InputDecoration(labelText: "Nama Lapangan", focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.lightBlue)), floatingLabelStyle: TextStyle(color: Colors.lightBlue)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ketCtrl,
              cursorColor: Colors.lightBlue,
              decoration:
                  const InputDecoration(labelText: "Keterangan (opsional)", focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.lightBlue)), floatingLabelStyle: TextStyle(color: Colors.lightBlue)
            ),),
            const SizedBox(height: 20),
            _loading
                ? CircularProgressIndicator(color: SilabatColors.primary)
                : ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: SilabatColors.primary,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24))),
                    child: const Text("Simpan"),
                  ),
          ],
        ),
      ),
    );
  }
}
