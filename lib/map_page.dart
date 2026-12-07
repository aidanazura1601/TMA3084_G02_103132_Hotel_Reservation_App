import 'package:flutter/material.dart';
import 'package:free_map/free_map.dart';

import 'brand.dart';
import 'services/hotel_store.dart';
import 'services/location_service.dart';

/// FCSIT, UNIMAS: where the map starts (Lesson 10, slide 21).
const fcsit = LatLng(1.46829, 110.42905);

/// The message for a denied permission, or null when there is nothing to say.
String? locationProblemMessage(LocationStatus status) => switch (status) {
  LocationStatus.denied =>
    'Location permission is off. Tap Locate me again and choose Allow, '
        'or allow location for this site in your browser settings.',
  LocationStatus.deniedForever =>
    'Location permission is blocked. Turn it on in your phone or browser '
        'settings, then tap Locate me.',
  _ => null,
};

/// Hotels on a MapTiler map, the user's position and the nearest hotel.
class MapPage extends StatefulWidget {
  const MapPage({
    super.key,
    required this.store,
    required this.location,
    required this.mapTilerKey,
  });

  final HotelStore store;
  final LocationService location;
  final String mapTilerKey;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _map = MapController();
  late final Stream<List<Hotel>> _hotelStream = widget.store.watchHotels();
  List<Hotel> _hotels = const [];
  Hotel? _selected;
  LatLng? _me;
  String? _nearest;
  String? _locationProblem;
  bool _locating = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _select(Hotel hotel) {
    setState(() => _selected = hotel);
    _map.move(LatLng(hotel.latitude, hotel.longitude), 16);
  }

  void _zoom(double change) =>
      _map.move(_map.camera.center, _map.camera.zoom + change);

  Future<void> _locateMe() async {
    setState(() => _locating = true);
    final result = await widget.location.locate();
    if (!mounted) return;
    setState(() => _locating = false);
    final problem = locationProblemMessage(result.status);
    if (problem != null) {
      // Issue #4: tell the user why there is no blue dot.
      setState(() => _locationProblem = problem);
      return;
    }
    if (!result.granted) return;

    final me = LatLng(result.latitude!, result.longitude!);
    final nearest = nearestHotel(_hotels, me.latitude, me.longitude);
    setState(() {
      _me = me;
      _locationProblem = null;
      _nearest = nearest == null
          ? 'No hotels yet. Add some in the Hotels tab.'
          : 'Nearest hotel: ${nearest.hotel.name}, '
                '${nearest.km.toStringAsFixed(1)} km away';
      if (nearest != null) _selected = nearest.hotel;
    });
    _map.move(me, 15);
  }

  Widget _mapButton(String tooltip, IconData icon, VoidCallback? onPressed) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: IconButton.filled(
          tooltip: tooltip,
          icon: Icon(icon),
          onPressed: onPressed,
        ),
      );

  Widget _buildMap() {
    final me = _me;
    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: const MapOptions(
            initialCenter: fcsit,
            initialZoom: 15,
            minZoom: 5,
            maxZoom: 19,
          ),
          children: [
            if (widget.mapTilerKey.isNotEmpty)
              TileLayer(
                urlTemplate:
                    'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
                    '?key=${widget.mapTilerKey}',
                userAgentPackageName: 'com.example.hotel_reservation_app',
              ),
            MarkerLayer(
              rotate: true,
              markers: [
                const Marker(
                  point: fcsit,
                  width: 40,
                  height: 40,
                  child: Tooltip(
                    message: 'FCSIT, UNIMAS',
                    child: Icon(Icons.school, color: Colors.green, size: 32),
                  ),
                ),
                for (final hotel in _hotels)
                  Marker(
                    point: LatLng(hotel.latitude, hotel.longitude),
                    width: 44,
                    height: 44,
                    child: GestureDetector(
                      onTap: () => _select(hotel),
                      child: Tooltip(
                        message: hotel.name,
                        child: Icon(
                          Icons.location_pin,
                          size: 40,
                          color: hotel.id == _selected?.id
                              ? Colors.red
                              : brandBrown,
                        ),
                      ),
                    ),
                  ),
                if (me != null)
                  Marker(
                    point: me,
                    width: 24,
                    height: 24,
                    child: const Tooltip(
                      message: 'You are here',
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.fromBorderSide(
                            BorderSide(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        if (widget.mapTilerKey.isEmpty)
          const Positioned(
            left: 12,
            top: 12,
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: Text('Map key missing: add MAPTILER_KEY to .env'),
              ),
            ),
          ),
        Positioned(
          right: 12,
          top: 12,
          child: Column(
            children: [
              _mapButton(
                'Locate me',
                Icons.my_location,
                _locating ? null : _locateMe,
              ),
              _mapButton(
                'Back to FCSIT',
                Icons.school,
                () => _map.move(fcsit, 15),
              ),
              _mapButton('Zoom in', Icons.add, () => _zoom(1)),
              _mapButton('Zoom out', Icons.remove, () => _zoom(-1)),
              _mapButton(
                'Rotate 45 degrees',
                Icons.rotate_right,
                () => _map.rotate(_map.camera.rotation + 45),
              ),
            ],
          ),
        ),
        const Positioned(
          left: 8,
          bottom: 4,
          child: Text(
            '© MapTiler © OpenStreetMap contributors',
            style: TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _buildList() {
    final selected = _selected;
    final nearest = _nearest;
    final problem = _locationProblem;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 230,
      child: ListView(
        children: [
          if (problem != null)
            Card(
              key: const ValueKey('location-problem'),
              color: scheme.errorContainer,
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: ListTile(
                leading: Icon(
                  Icons.location_disabled,
                  color: scheme.onErrorContainer,
                ),
                title: Text(
                  problem,
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ),
          if (nearest != null)
            Card(
              color: brandBlue,
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: ListTile(
                leading: const Icon(Icons.near_me, color: brandBrown),
                title: Text(nearest),
              ),
            ),
          ListTile(
            title: Text(
              selected == null ? 'Tap a hotel' : 'Selected: ${selected.name}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          for (final hotel in _hotels)
            ListTile(
              leading: Icon(hotelIcon(hotel.icon), color: brandBrown),
              title: Text(hotel.name),
              subtitle: Text(
                '${hotel.latitude.toStringAsFixed(4)}, '
                '${hotel.longitude.toStringAsFixed(4)}',
              ),
              selected: hotel.id == selected?.id,
              onTap: () => _select(hotel),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: brandAppBar('Hotel Map'),
      body: StreamBuilder<List<Hotel>>(
        stream: _hotelStream,
        builder: (context, snapshot) {
          _hotels = snapshot.data ?? const [];
          return Column(
            children: [
              Expanded(child: _buildMap()),
              _buildList(),
            ],
          );
        },
      ),
    );
  }
}
