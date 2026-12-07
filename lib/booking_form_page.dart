import 'package:flutter/material.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'services/reservation_store.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, this.reservations, this.userId = ''});

  /// Where a valid booking is saved. Null means "do not save" (Lab 06 tests).
  final ReservationStore? reservations;

  /// The signed in user who makes the booking.
  final String userId;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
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
      _dateError = null;
    });
  }

  bool _saving = false;

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final store = widget.reservations;
    if (store != null) {
      setState(() => _saving = true);
      try {
        await store.save(
          Reservation(
            userId: widget.userId,
            guestName: guest,
            phone: _phoneController.text.trim(),
            checkIn: _checkIn!,
            guests: _guests.round(),
            room: _room.name,
            breakfast: _breakfast,
          ),
        );
      } catch (_) {
        if (!mounted) return;
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the booking. Try again.')),
        );
        return;
      }
      if (!mounted) return;
      setState(() => _saving = false);
    }

    final checkInText = MaterialLocalizations.of(
      context,
    ).formatShortDate(_checkIn!);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Booking saved for $guest')));
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );
    final checkIn = _checkIn;
    final dateError = _dateError;
    final policyError = _policyError;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Room'),
        backgroundColor: const Color(0xFF3B2418),
        foregroundColor: const Color(0xFFF2E8DA),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B2418), Color(0xFF6B4A36)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Hero(
                      tag: hotelHeroTag,
                      child: Icon(
                        Icons.hotel,
                        size: 48,
                        color: Color(0xFF8EC5FF),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to Seaview Hotel',
                            style: TextStyle(
                              color: Color(0xFFF2E8DA),
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Fill in your details to reserve a room',
                            style: TextStyle(color: Color(0xFF8EC5FF)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Guest name',
                  prefixIcon: Icon(Icons.person),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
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
                  prefixIcon: Icon(Icons.phone),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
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
                      : MaterialLocalizations.of(
                          context,
                        ).formatShortDate(checkIn),
                ),
              ),
              if (dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(dateError, style: errorStyle),
                ),
              const SizedBox(height: 16),
              Text('Guests: ${_guests.round()}'),
              Slider(
                value: _guests,
                min: 1,
                max: 6,
                divisions: 5,
                label: '${_guests.round()}',
                onChanged: (value) => setState(() => _guests = value),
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
                onSelectionChanged: (selection) =>
                    setState(() => _room = selection.first),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: _RoomPreview(key: ValueKey(_room), room: _room),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Include breakfast'),
                secondary: const Icon(Icons.free_breakfast),
                value: _breakfast,
                onChanged: (value) => setState(() => _breakfast = value),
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
              FilledButton.icon(
                onPressed: _saving ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.check_circle),
                label: const Text('Reserve'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows the chosen room type; animated by the AnimatedSwitcher above.
class _RoomPreview extends StatelessWidget {
  const _RoomPreview({super.key, required this.room});

  final RoomPreference room;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, label) = switch (room) {
      RoomPreference.single => (Icons.single_bed, 'Single room selected'),
      RoomPreference.double => (Icons.bed, 'Double room selected'),
      RoomPreference.family => (Icons.family_restroom, 'Family room selected'),
    };

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.onSecondaryContainer),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
