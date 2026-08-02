// lib/screens/transaksi_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../theme/silabat_colors.dart';

class TransaksiScreen extends StatelessWidget {
  const TransaksiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference transaksiRef = 
        FirebaseFirestore.instance.collection('transaksi');

    return Scaffold(
      backgroundColor: SilabatColors.pageBg,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: const [
              Icon(Icons.attach_money, size: 28, color: Colors.green),
              SizedBox(width: 10),
              Text('Daftar Transaksi',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700))
            ]),
            const SizedBox(height: 4),
            const Text("Otomatis dari reservasi (Rp 75.000/jam)", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: transaksiRef.orderBy('updatedAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Text('Error: ${snapshot.error}');
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) return const Center(child: Text("Belum ada transaksi"));

                  return ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_,__) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final total = data['totalHarga'] ?? 0;
                      final nama = data['namaPemesan'] ?? '-';
                      final lapangan = data['lapanganName'] ?? '-';
                      final durasi = (data['durasiJam'] ?? 0).toStringAsFixed(1);
                      final tgl = data['tanggalTransaksi'] is Timestamp 
                          ? (data['tanggalTransaksi'] as Timestamp).toDate() 
                          : DateTime.now();

                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green[100],
                            child: const Icon(Icons.receipt, color: Colors.green),
                          ),
                          title: Text(nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("$lapangan • $durasi Jam\n${DateFormat.yMMMMd().format(tgl)}"),
                          trailing: Text(
                            "Rp ${NumberFormat("#,###").format(total)}",
                            style: const TextStyle(
                              fontSize: 16, 
                              fontWeight: FontWeight.bold, 
                              color: Colors.green
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}