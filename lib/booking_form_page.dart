import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    this.onLogout,
    this.firestore,
    this.hotelId,
    this.hotelName,
  });

  final VoidCallback? onLogout;
  final FirebaseFirestore? firestore;
  final String? hotelId;
  final String? hotelName;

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
  String? _dateError2;
  String? _policyError;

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
      _checkOut = null;
      _dateError = null;
      _dateError2 = null;
    });
  }

  Future<bool> _saveReservation() async {
    final db = widget.firestore;
    if (db == null) return true;
    try {
      await db.collection('reservations').add({
        'checkIn': Timestamp.fromDate(_checkIn!),
        'checkOut': Timestamp.fromDate(_checkOut!),
        'userId': FirebaseAuth.instance.currentUser?.uid,
        'hotelId': widget.hotelId,
        'hotelName': widget.hotelName,
        'guest': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'guests': _guests.round(),
        'room': _room.name,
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

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();

    final dateError = validateCheckIn(_checkIn);
    final dateError2 = validateCheckout(_checkOut);
    final policyError = validateAgreement(_accepted);

    setState(() {
      _dateError = dateError;
      _dateError2 = dateError2;
      _policyError = policyError;
    });

    if (!formIsValid ||
        dateError != null ||
        dateError2 != null ||
        policyError != null) {
      return;
    }

    if (_checkIn == null || _checkOut == null) return;

    if (!_checkOut!.isAfter(_checkIn!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check-out must be after check-in')),
      );
      return;
    }

    if (!await _saveReservation()) return;
    if (!mounted) return;

    final guest = _nameController.text.trim();

    final checkInText = MaterialLocalizations.of(context)
        .formatShortDate(_checkIn!);

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Booking saved for $guest')));

    Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOut),
                ),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final checkIn = _checkIn;
    final checkOut = _checkOut;
    final dateError = _dateError;
    final dateError2 = _dateError2;
    final policyError = _policyError;
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );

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
                      : MaterialLocalizations.of(context)
                            .formatShortDate(checkIn),
                ),
              ),
              if (dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(dateError, style: errorStyle),
                ),
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(
                  _checkOut == null
                      ? 'Select check-out date'
                      : '${_checkOut!.day}/${_checkOut!.month}/${_checkOut!.year}',
                ),
                onPressed: () async {
                  final start = _checkIn ?? DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: start.add(const Duration(days: 1)),
                    firstDate: start.add(const Duration(days: 1)),
                    lastDate: start.add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _checkOut = picked);
                },
              ),
              if (dateError2 != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(dateError2, style: errorStyle),
                ),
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
