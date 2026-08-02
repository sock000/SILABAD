// lib/pages/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../theme/silabat_colors.dart';

// Dashboard Page sekarang berfungsi sebagai halaman Ringkasan (Summary)
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SilabatColors.pageBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Dashboard & Statistik", 
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
            const SizedBox(height: 20),
            
            // Widget Pemasukan (Total Transaksi)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('transaksi').snapshots(),
              builder: (context, snap) {
                if(!snap.hasData) return const LinearProgressIndicator();
                final docs = snap.data!.docs;
                int totalIncome = 0;
                for(var doc in docs) {
                  totalIncome += (doc['totalHarga'] as num).toInt();
                }
                
                return Card(
                  color: Colors.blueAccent,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Total Pemasukan", style: TextStyle(color: Colors.white70, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text("Rp ${NumberFormat("#,###").format(totalIncome)}", 
                          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text("${docs.length} Transaksi Selesai", style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 20),
            const Text("Jadwal Turnamen Terbaru", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // Ringkasan Turnamen
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('turnamen').limit(5).snapshots(),
              builder: (context, snap) {
                if(!snap.hasData) return const SizedBox();
                final docs = snap.data!.docs;
                return Column(
                  children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.emoji_events, color: Colors.orange),
                        title: Text(data['nama'] ?? '-'),
                        subtitle: Text("${data['teamA']} vs ${data['teamB']}"),
                        trailing: Text(data['status'] ?? ''),
                      ),
                    );
                  }).toList(),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}