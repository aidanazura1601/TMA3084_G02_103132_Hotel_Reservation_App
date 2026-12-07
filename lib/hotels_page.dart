import 'package:flutter/material.dart';

import 'brand.dart';
import 'services/hotel_store.dart';

/// The `hotels` collection: list, add, edit and delete (CRUD).
class HotelsPage extends StatelessWidget {
  const HotelsPage({super.key, required this.store});

  final HotelStore store;

  Future<void> _run(BuildContext context, Future<void> task, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await task;
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save. Check your connection.')),
      );
    }
  }

  Future<void> _add(BuildContext context) async {
    final hotel = await showDialog<Hotel>(
      context: context,
      builder: (_) => const HotelDialog(),
    );
    if (hotel == null || !context.mounted) return;
    await _run(context, store.add(hotel), '${hotel.name} added');
  }

  Future<void> _edit(BuildContext context, Hotel hotel) async {
    final changed = await showDialog<Hotel>(
      context: context,
      builder: (_) => HotelDialog(hotel: hotel),
    );
    if (changed == null || !context.mounted) return;
    await _run(
      context,
      store.update(changed.copyWith(id: hotel.id)),
      '${changed.name} updated',
    );
  }

  Future<void> _delete(BuildContext context, Hotel hotel) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete hotel?'),
        content: Text('${hotel.name} will be removed for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
    await _run(context, store.delete(hotel.id), '${hotel.name} deleted');
  }

  Future<void> _addSamples(BuildContext context) async {
    Future<void> addAll() async {
      for (final hotel in sampleHotels) {
        await store.add(hotel);
      }
    }

    await _run(context, addAll(), 'Sample hotels added');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: brandAppBar('Our Hotels'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add),
        label: const Text('Add hotel'),
      ),
      body: StreamBuilder<List<Hotel>>(
        stream: store.watchHotels(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final hotels = snapshot.data!;
          if (hotels.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.apartment, size: 56, color: brandBrown),
                  const SizedBox(height: 8),
                  const Text('No hotels yet.'),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _addSamples(context),
                    icon: const Icon(Icons.auto_fix_high),
                    label: const Text('Add sample hotels'),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: hotels.length,
            itemBuilder: (context, index) {
              final hotel = hotels[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                  leading: CircleAvatar(
                    backgroundColor: brandBlue,
                    child: Icon(hotelIcon(hotel.icon), color: brandBrown),
                  ),
                  title: Text(
                    hotel.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(hotel.description),
                  onTap: () => _edit(context, hotel),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit ${hotel.name}',
                        icon: const Icon(Icons.edit),
                        onPressed: () => _edit(context, hotel),
                      ),
                      IconButton(
                        tooltip: 'Delete ${hotel.name}',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(context, hotel),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

String? _required(String? value, String what) =>
    (value?.trim() ?? '').isEmpty ? 'Please enter the $what' : null;

String? validateLatitude(String? value) {
  final number = double.tryParse(value?.trim() ?? '');
  if (number == null || number < -90 || number > 90) {
    return 'Latitude is a number from -90 to 90';
  }
  return null;
}

String? validateLongitude(String? value) {
  final number = double.tryParse(value?.trim() ?? '');
  if (number == null || number < -180 || number > 180) {
    return 'Longitude is a number from -180 to 180';
  }
  return null;
}

/// Add a new hotel, or edit one when [hotel] is given.
class HotelDialog extends StatefulWidget {
  const HotelDialog({super.key, this.hotel});

  final Hotel? hotel;

  @override
  State<HotelDialog> createState() => _HotelDialogState();
}

class _HotelDialogState extends State<HotelDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.hotel?.name);
  late final _description = TextEditingController(
    text: widget.hotel?.description,
  );
  late final _latitude = TextEditingController(
    text: '${widget.hotel?.latitude ?? unimasLatitude}',
  );
  late final _longitude = TextEditingController(
    text: '${widget.hotel?.longitude ?? unimasLongitude}',
  );
  late String _icon = widget.hotel?.icon ?? 'hotel';

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Hotel(
        name: _name.text.trim(),
        description: _description.text.trim(),
        icon: _icon,
        latitude: double.parse(_latitude.text.trim()),
        longitude: double.parse(_longitude.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.hotel != null;
    return AlertDialog(
      title: Text(editing ? 'Edit hotel' : 'Add hotel'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: brandInput('Hotel name', Icons.apartment),
                validator: (v) => _required(v, 'hotel name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                decoration: brandInput('Description', Icons.notes),
                validator: (v) => _required(v, 'description'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final entry in hotelIcons.entries)
                    ChoiceChip(
                      label: Icon(entry.value, size: 20),
                      tooltip: entry.key,
                      selected: _icon == entry.key,
                      onSelected: (_) => setState(() => _icon = entry.key),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _latitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: brandInput('Latitude', Icons.south),
                validator: validateLatitude,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _longitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: brandInput('Longitude', Icons.east),
                validator: validateLongitude,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
