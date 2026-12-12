import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hotel_reservation_app/features/booking/booking_form_page.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    this.firestore,
    this.hotelId,
    this.hotelName,
    this.guests,
    this.checkIn,
  });

  final FirebaseFirestore? firestore;
  final String? hotelId;
  final String? hotelName;
  final int? guests;
  final String? checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Room')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.hotelName != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.hotelName!,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              )
            else if (widget.checkIn != null || widget.guests != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Check-in ${widget.checkIn ?? '-'}\n${widget.guests ?? 0} guests',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            if (widget.firestore == null)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Room data is unavailable'),
              )
            else
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream:
                    (widget.hotelId == null
                            ? widget.firestore!.collectionGroup('rooms')
                            : widget.firestore!
                                  .collection('hotels')
                                  .doc(widget.hotelId)
                                  .collection('rooms'))
                        .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Could not load rooms: ${snapshot.error}'),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final rooms = snapshot.data!.docs;
                  if (rooms.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No rooms available'),
                    );
                  }

                  return ExpansionPanelList.radio(
                    dividerColor: Colors.grey.shade300,
                    elevation: 1,
                    materialGapSize: 1,
                    children: [for (final doc in rooms) _buildRoomPanel(doc)],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  ExpansionPanelRadio _buildRoomPanel(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final room = doc.data();
    final type = room['type']?.toString() ?? 'Room';
    final description = room['description']?.toString() ?? '';
    final capacity = room['capacity'];
    final price = room['pricePerNight'];
    return ExpansionPanelRadio(
      value: doc.reference.path,
      canTapOnHeader: true,
      headerBuilder: (context, _) => ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: const Icon(Icons.bed),
        ),
        title: Text(type, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('RM ${price ?? '-'} / night'),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (description.isNotEmpty) Text(description),
              if (capacity != null) ...[
                const SizedBox(height: 8),
                Text('Up to $capacity guests'),
              ],
              const SizedBox(height: 8),
              const Chip(
                avatar: Icon(Icons.check_circle, size: 18),
                label: Text('Free cancellation'),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => _chooseRoom(doc, room),
                child: const Text('Choose this room'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _chooseRoom(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    Map<String, dynamic> room,
  ) async {
    final db = widget.firestore;
    if (db == null) return;
    final hotelId = widget.hotelId ?? doc.reference.parent.parent?.id;
    if (hotelId == null) return;
    var hotelName = widget.hotelName;
    if (hotelName == null) {
      final hotel = await db.collection('hotels').doc(hotelId).get();
      hotelName = hotel.data()?['name']?.toString() ?? 'Hotel';
    }
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingFormPage(
          firestore: db,
          hotelId: hotelId,
          hotelName: hotelName,
          roomId: doc.id,
          roomType: room['type']?.toString(),
          pricePerNight: room['pricePerNight'] as num?,
        ),
      ),
    );
  }
}
