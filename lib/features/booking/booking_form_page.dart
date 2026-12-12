import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hotel_reservation_app/features/booking/booking_confirmation_page.dart';
import 'package:hotel_reservation_app/features/hotels/room_list_page.dart';
import 'package:hotel_reservation_app/core/validation/validators.dart';

enum RoomPreference { single, double, family }

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    this.onLogout,
    this.firestore,
    this.hotelId,
    this.hotelName,
    this.roomId,
    this.roomType,
    this.pricePerNight,
    this.auth,
  });

  final VoidCallback? onLogout;
  final FirebaseFirestore? firestore;
  final String? hotelId;
  final String? hotelName;
  final String? roomId;
  final String? roomType;
  final num? pricePerNight;
  final FirebaseAuth? auth;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  DateTime? _checkOut;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _checkOutError;
  String? _policyError;

  // True when the user already chose a room on the Hotel Details page.
  bool get _fromHotel => widget.roomId != null;

  int get _nights {
    final inDate = _checkIn;
    final outDate = _checkOut;
    if (inDate == null || outDate == null) return 0;
    return outDate.difference(inDate).inDays;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
      final out = _checkOut;
      if (out != null && !out.isAfter(picked)) _checkOut = null;
    });
  }

  Future<void> _pickCheckOut() async {
    final start = _checkIn ?? DateTime.now();
    final first = start.add(const Duration(days: 1));
    final current = _checkOut;
    final picked = await showDatePicker(
      context: context,
      initialDate: (current != null && current.isAfter(start))
          ? current
          : first,
      firstDate: first,
      lastDate: first.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkOut = picked;
      _checkOutError = null;
    });
  }

  Future<bool> _saveReservation() async {
    final db = widget.firestore;
    if (db == null) return true;
    try {
      await db.collection('reservations').add({
        'userId': (widget.auth ?? FirebaseAuth.instance).currentUser?.uid,
        'hotelId': widget.hotelId,
        'hotelName': widget.hotelName,
        'guest': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'checkIn': Timestamp.fromDate(_checkIn!),
        if (_fromHotel) ...{
          'checkOut': Timestamp.fromDate(_checkOut!),
          'roomId': widget.roomId,
          'roomType': widget.roomType,
          'pricePerNight': widget.pricePerNight,
          'totalPrice': (widget.pricePerNight ?? 0) * _nights,
        },
        'guests': _guests.round(),
        'room': widget.roomType ?? _room.name,
        'breakfast': _breakfast,
        'status': 'Confirmed',
        'created_at': FieldValue.serverTimestamp(),
      });
      return true;
    } on FirebaseException catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save: ${e.message}')));
      return false;
    }
  }

  PageRouteBuilder<void> _fadeSlide(Widget page) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.1),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
          child: child,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    final checkOutError = (_fromHotel && _checkOut == null)
        ? 'Choose a check-out date'
        : null;
    setState(() {
      _dateError = dateError;
      _checkOutError = checkOutError;
      _policyError = policyError;
    });
    if (!formIsValid ||
        dateError != null ||
        checkOutError != null ||
        policyError != null) {
      return;
    }
    if (!await _saveReservation()) return;
    if (!mounted) return;

    final guest = _nameController.text.trim();
    final loc = MaterialLocalizations.of(context);
    final checkInText = loc.formatShortDate(_checkIn!);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Booking saved for $guest')));

    if (_fromHotel) {
      Navigator.pushReplacement(
        context,
        _fadeSlide(
          BookingConfirmationPage(
            hotelName: widget.hotelName ?? 'Hotel',
            roomType: widget.roomType ?? '-',
            guest: guest,
            checkIn: checkInText,
            checkOut: loc.formatShortDate(_checkOut!),
            nights: _nights,
            total: (widget.pricePerNight ?? 0) * _nights,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        _fadeSlide(
          RoomListPage(
            firestore: widget.firestore ?? FirebaseFirestore.instance,
            guests: _guests.round(),
            checkIn: checkInText,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkIn = _checkIn;
    final checkOut = _checkOut;
    final dateError = _dateError;
    final checkOutError = _checkOutError;
    final policyError = _policyError;
    final loc = MaterialLocalizations.of(context);
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );
    final price = widget.pricePerNight ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.hotelName ?? 'Book a Room'),
        actions: [
          if (widget.onLogout != null)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Log out',
              onPressed: widget.onLogout,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00695C), Color(0xFF26A69A)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.hotel, size: 40, color: Colors.white),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Welcome to ${widget.hotelName ?? 'Seaside Hotel'}\n'
                          'Plan your perfect stay',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_fromHotel) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.bed),
                    title: Text(widget.roomType ?? '-'),
                    subtitle: Text(
                      _nights > 0
                          ? '$_nights night(s) · Total RM '
                                '${(price * _nights).toStringAsFixed(2)}'
                          : 'Choose your dates to see the total',
                    ),
                    trailing: Text('RM $price / night'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Guest name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                ),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                ),
                validator: validatePhone,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  checkIn == null
                      ? 'Choose check-in date'
                      : loc.formatShortDate(checkIn),
                ),
              ),
              if (dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(dateError, style: errorStyle),
                ),
              if (_fromHotel) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _pickCheckOut,
                  icon: const Icon(Icons.event_available),
                  label: Text(
                    checkOut == null
                        ? 'Choose check-out date'
                        : loc.formatShortDate(checkOut),
                  ),
                ),
                if (checkOutError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 12),
                    child: Text(checkOutError, style: errorStyle),
                  ),
              ],
              const SizedBox(height: 16),
              Text('Guests: ${_guests.round()}'),
              Slider(
                value: _guests,
                min: 1,
                max: 6,
                divisions: 5,
                label: _guests.round().toString(),
                onChanged: (double value) {
                  setState(() => _guests = value);
                },
              ),
              if (!_fromHotel) ...[
                const SizedBox(height: 8),
                SegmentedButton<RoomPreference>(
                  segments: const [
                    ButtonSegment(
                      value: RoomPreference.single,
                      label: Text('Single'),
                    ),
                    ButtonSegment(
                      value: RoomPreference.double,
                      label: Text('Double'),
                    ),
                    ButtonSegment(
                      value: RoomPreference.family,
                      label: Text('Family'),
                    ),
                  ],
                  selected: {_room},
                  onSelectionChanged: (Set<RoomPreference> selection) {
                    setState(() => _room = selection.first);
                  },
                ),
              ],
              SwitchListTile(
                title: const Text('Include breakfast'),
                value: _breakfast,
                onChanged: (bool value) {
                  setState(() => _breakfast = value);
                },
              ),
              CheckboxListTile(
                title: const Text('I accept the hotel policy'),
                value: _accepted,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (bool? value) {
                  setState(() {
                    _accepted = value ?? false;
                    _policyError = null;
                  });
                },
              ),
              if (policyError != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(policyError, style: errorStyle),
                ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _submit, child: const Text('Reserve')),
            ],
          ),
        ),
      ),
    );
  }
}
