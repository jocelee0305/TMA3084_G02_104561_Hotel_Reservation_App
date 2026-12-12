import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

class ReservationsPage extends StatelessWidget {
  const ReservationsPage({super.key, this.firestore, this.auth});

  final FirebaseFirestore? firestore;
  final FirebaseAuth? auth;

  String _fmt(dynamic ts) {
    if (ts is! Timestamp) return '-';
    final d = ts.toDate();
    return '${d.day}/${d.month}/${d.year}';
  }

  void _showDetails(BuildContext context, QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final status = data['status'] ?? 'Confirmed';
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['hotelName'] ?? '-',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text('Status: $status'),
            Text('Room: ${data['room'] ?? '-'}'),
            Text('Check-in: ${_fmt(data['checkIn'])}'),
            Text('Check-out: ${_fmt(data['checkOut'])}'),
            Text(
              'Guest: ${data['guest'] ?? '-'}  (${data['guests'] ?? 1} guests)',
            ),
            Text('Phone: ${data['phone'] ?? '-'}'),
            Text('Breakfast: ${data['breakfast'] == true ? 'Yes' : 'No'}'),
            if (status == 'Confirmed') ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: () async {
                    await doc.reference.update({'status': 'Cancelled'});
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Reservation cancelled')),
                    );
                  },
                  child: const Text('Cancel Reservation'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = firestore ?? FirebaseFirestore.instance;
    final uid = (auth ?? FirebaseAuth.instance).currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('My Reservations')),
      body: StreamBuilder<QuerySnapshot>(
        stream: db
            .collection('reservations')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final ta = (a.data() as Map)['created_at'];
              final tb = (b.data() as Map)['created_at'];
              if (ta is! Timestamp || tb is! Timestamp) return 0;
              return tb.compareTo(ta);
            });
          if (docs.isEmpty) {
            return const Center(child: Text('No reservations yet'));
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final status = d['status'] ?? 'Confirmed';
              return Card(
                child: ListTile(
                  leading: Icon(
                    status == 'Cancelled'
                        ? Icons.cancel_outlined
                        : Icons.check_circle_outline,
                  ),
                  title: Text(d['hotelName'] ?? '-'),
                  subtitle: Text(
                    '${_fmt(d['checkIn'])} → ${_fmt(d['checkOut'])} · $status',
                  ),
                  onTap: () => _showDetails(context, docs[i]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
