// lib/screens/add_reservasi_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../theme/silabat_colors.dart';

class AddReservasiScreen extends StatefulWidget {
  final String? existingId;
  final Map<String, dynamic>? existingData;
  const AddReservasiScreen({super.key, this.existingId, this.existingData});

  @override
  State<AddReservasiScreen> createState() => _AddReservasiScreenState();
}

class _AddReservasiScreenState extends State<AddReservasiScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _namaCtrl = TextEditingController();
  
  DateTime? _pickedStart;
  DateTime? _pickedEnd;
  bool _loading = false;
  
  // Harga per jam
  final int hargaPerJam = 75000;

  final CollectionReference _reservasiRef = FirebaseFirestore.instance.collection('reservasi');
  final CollectionReference _lapanganRef = FirebaseFirestore.instance.collection('lapangan');
  // Referensi ke koleksi transaksi
  final CollectionReference _transaksiRef = FirebaseFirestore.instance.collection('transaksi');

  String? _selectedLapanganId;
  String? _selectedLapanganName;
  String? _selectedLapanganImage;

  @override
  void initState() {
    super.initState();
    _maybePrefill();
  }

  void _maybePrefill() {
    final existing = widget.existingData;
    if (existing == null) return;
    _namaCtrl.text = (existing['nama'] ?? '').toString();
    _selectedLapanganId = existing['lapanganId']?.toString();
    _selectedLapanganName = existing['lapanganName']?.toString();
    _selectedLapanganImage = existing['lapanganImage']?.toString();
    _pickedStart = _toDateTime(existing['start'] ?? existing['tanggal']);
    _pickedEnd = _toDateTime(existing['end'] ?? existing['tanggal_selesai']);
    
    if (_pickedStart != null && _pickedEnd == null) {
      _pickedEnd = _pickedStart!.add(const Duration(hours: 1));
    }
  }

  DateTime? _toDateTime(dynamic raw) {
    if (raw == null) return null;
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  String _formatPicked(DateTime? dt) {
    if (dt == null) return 'Pilih tanggal & jam';
    return DateFormat.yMMMMd().add_jm().format(dt);
  }

  Future<void> _pickStartDateTime() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _pickedStart ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (pickedDate == null) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_pickedStart ?? now),
    );
    if (pickedTime == null) return;
    setState(() {
      _pickedStart = DateTime(pickedDate.year, pickedDate.month, pickedDate.day,
          pickedTime.hour, pickedTime.minute);
      // Auto set end time 1 hour later if invalid
      if (_pickedEnd == null || !_pickedEnd!.isAfter(_pickedStart!)) {
        _pickedEnd = _pickedStart!.add(const Duration(hours: 1));
      }
    });
  }

  Future<void> _pickEndDateTime() async {
    if (_pickedStart == null) {
      _showError('Pilih tanggal & jam mulai terlebih dahulu.');
      return;
    }
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _pickedEnd ?? _pickedStart!.add(const Duration(hours: 1)),
      firstDate: DateTime(_pickedStart!.year - 1),
      lastDate: DateTime(_pickedStart!.year + 2),
    );
    if (pickedDate == null) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
          _pickedEnd ?? _pickedStart!.add(const Duration(hours: 1))),
    );
    if (pickedTime == null) return;
    final chosen = DateTime(pickedDate.year, pickedDate.month, pickedDate.day,
        pickedTime.hour, pickedTime.minute);
    
    if (!chosen.isAfter(_pickedStart!)) {
      _showError('Waktu selesai harus lebih besar dari waktu mulai.');
      return;
    }
    setState(() => _pickedEnd = chosen);
  }

  Future<void> _saveReservasi() async {
    if (!_formKey.currentState!.validate()) return;
    if (_pickedStart == null || _pickedEnd == null) return;
    if (_selectedLapanganId == null) {
      _showError('Silakan pilih lapangan.');
      return;
    }

    setState(() => _loading = true);

    // 1. Hitung Durasi dan Harga
    final duration = _pickedEnd!.difference(_pickedStart!);
    final double jam = duration.inMinutes / 60.0;
    // Harga: Jam * 75.000 (dibulatkan)
    final int totalHarga = (jam * hargaPerJam).ceil();

    final created = Timestamp.now();
    
    // Data Reservasi
    final Map<String, dynamic> resData = {
      'nama': _namaCtrl.text.trim(),
      'start': Timestamp.fromDate(_pickedStart!),
      'end': Timestamp.fromDate(_pickedEnd!),
      'userId': 'admin_entry',
      'status': 'confirmed',
      'lapanganId': _selectedLapanganId,
      'lapanganName': _selectedLapanganName ?? '',
      'lapanganImage': _selectedLapanganImage ?? '',
      'updatedAt': created,
      'createdAt': widget.existingId == null ? created : null, // keep original if edit
    };
    // remove nulls
    resData.removeWhere((key, value) => value == null);

    try {
      String docId = widget.existingId ?? 'resv_${DateTime.now().millisecondsSinceEpoch}';

      // 2. Simpan Reservasi
      if (widget.existingId != null) {
        await _reservasiRef.doc(docId).update(resData);
      } else {
        resData['createdAt'] = created;
        await _reservasiRef.doc(docId).set(resData);
      }

      // 3. Simpan/Update Transaksi Otomatis
      // Menggunakan docId yang sama dengan reservasi agar tersambung
      final Map<String, dynamic> transData = {
        'reservasiId': docId,
        'namaPemesan': _namaCtrl.text.trim(),
        'lapanganName': _selectedLapanganName ?? '',
        'totalHarga': totalHarga,
        'durasiJam': jam,
        'tanggalTransaksi': Timestamp.fromDate(_pickedStart!), // Tanggal main
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      // Gunakan set dengan merge: true agar data lain di transaksi tidak hilang jika ada
      await _transaksiRef.doc(docId).set(transData, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Tersimpan! Biaya: Rp ${NumberFormat("#,###").format(totalHarga)}'),
        backgroundColor: Colors.green,
      ));
      Navigator.of(context).pop(true);
    } catch (e) {
      _showError('Gagal menyimpan: $e');
      setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    if(!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildLapanganDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: _lapanganRef.orderBy('createdAt').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const LinearProgressIndicator();
        final docs = snap.data!.docs;
        
        final items = docs.map((d) {
          final data = d.data() as Map<String, dynamic>;
          return DropdownMenuItem<String>(
            value: d.id,
            child: Text(data['nama'] ?? 'Tanpa Nama'),
          );
        }).toList();

        // Auto select first if needed
        if (_selectedLapanganId == null && docs.isNotEmpty) {
           // logic to auto select
        }

        return DropdownButtonFormField<String>(
          initialValue: _selectedLapanganId,
          decoration: const InputDecoration(labelText: 'Pilih Lapangan', border: OutlineInputBorder()),
          items: items,
          onChanged: (val) {
            final doc = docs.firstWhere((d) => d.id == val);
            final data = doc.data() as Map<String, dynamic>;
            setState(() {
              _selectedLapanganId = val;
              _selectedLapanganName = data['nama'];
              _selectedLapanganImage = data['imageUrl'];
            });
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingId != null ? 'Edit Reservasi' : 'Tambah Reservasi'),
        backgroundColor: SilabatColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Pemesan', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              _buildLapanganDropdown(),
              const SizedBox(height: 12),
              ListTile(
                title: Text(_formatPicked(_pickedStart)),
                subtitle: const Text("Waktu Mulai"),
                trailing: const Icon(Icons.calendar_today),
                shape: RoundedRectangleBorder(side: BorderSide(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(4)),
                onTap: _pickStartDateTime,
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text(_formatPicked(_pickedEnd)),
                subtitle: const Text("Waktu Selesai"),
                trailing: const Icon(Icons.access_time),
                shape: RoundedRectangleBorder(side: BorderSide(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(4)),
                onTap: _pickEndDateTime,
              ),
              const SizedBox(height: 20),
              // Estimasi Harga Display
              if (_pickedStart != null && _pickedEnd != null && _pickedEnd!.isAfter(_pickedStart!))
                Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.green[50],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Estimasi Biaya:", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        "Rp ${NumberFormat("#,###").format(((_pickedEnd!.difference(_pickedStart!).inMinutes/60) * hargaPerJam).ceil())}",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveReservasi,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: SilabatColors.primary
                  ),
                  child: _loading 
                    ? const CircularProgressIndicator() 
                    : const Text("Simpan & Update Transaksi"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}