// lib/screens/turnamen_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../theme/silabat_colors.dart';
import 'add_turnamen_screen.dart'; // import yang benar

class TurnamenScreen extends StatefulWidget {
  const TurnamenScreen({super.key});
  @override
  State<TurnamenScreen> createState() => _TurnamenScreenState();
}

class _TurnamenScreenState extends State<TurnamenScreen> {
  final CollectionReference ref = FirebaseFirestore.instance.collection('turnamen');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SilabatColors.pageBg,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [
            Icon(Icons.emoji_events, size: 28),
            SizedBox(width: 10),
            Text('Daftar Turnamen',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700))
          ]),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: ref.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Text('Error: ${snapshot.error}');
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: SilabatColors.primary));
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) return const Center(child: Text('Belum ada turnamen'));

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    
                    final nama = data['nama'] ?? '-';
                    final teamA = data['teamA'] ?? '?';
                    final teamB = data['teamB'] ?? '?';
                    final status = data['status'] ?? 'Belum Mulai';
                    
                    String tanggal = '';
                    if (data['tanggal'] != null) {
                      tanggal = DateFormat.yMMMMd().format((data['tanggal'] as Timestamp).toDate());
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.orange[100],
                          child: const Icon(Icons.emoji_events, color: Colors.orange),
                        ),
                        title: Text(nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tanggal),
                            const SizedBox(height: 4),
                            Text("$teamA VS $teamB", style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
                            Text("Status: $status", style: TextStyle(color: status == 'Belum Mulai' ? Colors.grey : Colors.green)),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Tombol Edit Full
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => 
                                  AddTurnamenScreen(existingId: doc.id, existingData: data)
                                ));
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await ref.doc(doc.id).delete();
                              },
                            ),
                          ],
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
        backgroundColor: SilabatColors.primary,
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTurnamenScreen()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}