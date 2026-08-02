// lib/screens/add_turnamen_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../theme/silabat_colors.dart';

class AddTurnamenScreen extends StatefulWidget {
  final String? existingId;
  final Map<String, dynamic>? existingData; // Tambahan untuk edit

  const AddTurnamenScreen({super.key, this.existingId, this.existingData});

  @override
  State<AddTurnamenScreen> createState() => _AddTurnamenScreenState();
}

class _AddTurnamenScreenState extends State<AddTurnamenScreen> {
  final TextEditingController _namaCtrl = TextEditingController();
  final TextEditingController _teamACtrl = TextEditingController();
  final TextEditingController _teamBCtrl = TextEditingController();
  final TextEditingController _tanggalCtrl = TextEditingController();
  
  String _status = 'Belum Mulai'; // Default
  final List<String> _statusOptions = ['Belum Mulai', 'Tim A Menang', 'Tim B Menang', 'Seri'];

  final CollectionReference ref = FirebaseFirestore.instance.collection('turnamen');
  bool _loading = false;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      final d = widget.existingData!;
      _namaCtrl.text = d['nama'] ?? '';
      _teamACtrl.text = d['teamA'] ?? '';
      _teamBCtrl.text = d['teamB'] ?? '';
      _status = d['status'] ?? 'Belum Mulai';
      
      if (d['tanggal'] != null && d['tanggal'] is Timestamp) {
        _selectedDate = (d['tanggal'] as Timestamp).toDate();
        _tanggalCtrl.text = DateFormat.yMMMMd().format(_selectedDate!);
      }
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _selectedDate = picked;
      _tanggalCtrl.text = DateFormat.yMMMMd().format(picked);
    });
  }

  Future<void> _save() async {
    final nama = _namaCtrl.text.trim();
    if (nama.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama turnamen wajib diisi')));
      return;
    }
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih tanggal turnamen')));
      return;
    }

    setState(() => _loading = true);
    try {
      final data = {
        'nama': nama,
        'tanggal': Timestamp.fromDate(_selectedDate!),
        'teamA': _teamACtrl.text.trim(),
        'teamB': _teamBCtrl.text.trim(),
        'status': _status,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (widget.existingId != null) {
        // Mode Edit
        await ref.doc(widget.existingId).update(data);
      } else {
        // Mode Tambah Baru
        final docId = 'turn_${DateTime.now().millisecondsSinceEpoch}';
        data['createdAt'] = FieldValue.serverTimestamp();
        await ref.doc(docId).set(data);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data Turnamen Disimpan')));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existingId != null ? 'Edit Turnamen' : 'Tambah Turnamen')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(labelText: 'Nama Turnamen', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tanggalCtrl,
              decoration: const InputDecoration(
                labelText: 'Tanggal', border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: () => _pickDate(context),
            ),
            const SizedBox(height: 20),
            const Text("Detail Pertandingan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextField(controller: _teamACtrl, decoration: const InputDecoration(labelText: 'Tim A', border: OutlineInputBorder()))),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text("VS")),
                Expanded(child: TextField(controller: _teamBCtrl, decoration: const InputDecoration(labelText: 'Tim B', border: OutlineInputBorder()))),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _statusOptions.contains(_status) ? _status : _statusOptions.first,
              items: _statusOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => _status = val!),
              decoration: const InputDecoration(labelText: 'Hasil / Status', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            _loading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: SilabatColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: const Text('Simpan'),
                  ),
          ],
        ),
      ),
    );
  }
}