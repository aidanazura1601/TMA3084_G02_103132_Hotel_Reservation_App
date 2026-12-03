import 'package:flutter/material.dart';

import 'room_type.dart';

/// Shared Hero tag: the hotel icon flies from the form to this page.
const hotelHeroTag = 'hotel-icon';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  late final List<RoomType> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Room'),
        backgroundColor: const Color(0xFF3B2418),
        foregroundColor: const Color(0xFFF2E8DA),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Hero(
                      tag: hotelHeroTag,
                      child: Icon(
                        Icons.hotel,
                        size: 40,
                        color: Color(0xFF3B2418),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.calendar_month, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                'Check-in ${widget.checkIn}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.people, size: 18),
                              const SizedBox(width: 6),
                              Text('${widget.guests} guests'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ExpansionPanelList(
              elevation: 2,
              expansionCallback: (index, isExpanded) {
                setState(() {
                  _rooms[index].isExpanded = isExpanded;
                });
              },
              children: [
                for (final room in _rooms)
                  ExpansionPanel(
                    canTapOnHeader: true,
                    isExpanded: room.isExpanded,
                    headerBuilder: (context, isExpanded) => ListTile(
                      leading: CircleAvatar(
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(
                          room.icon,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      title: Text(
                        room.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    body: ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(room.description),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
