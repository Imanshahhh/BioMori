
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import '../data/sighting.dart';
import '../data/sighting_db.dart';
import '../services/device_service.dart';
import '../theme.dart';
import '../utils/date_text.dart';
import 'sighting_entry_screen.dart';

const LatLng _kualaLumpur = LatLng(3.1390, 101.6869);

class MapScreen extends StatefulWidget {
  final bool showAll; // admin: show every user's sightings

  const MapScreen({super.key, this.showAll = false});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _controller = MapController();
  List<Sighting> _all = [];
  String _selectedCategory = 'All';
  int? _selectedId;
  LatLng? _me;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<Sighting> data = [];

    try {
      data = widget.showAll
          ? await SightingDb.instance.getEverything()
          : await SightingDb.instance.getAll();
    } catch (e) {
      debugPrint('Map load failed: $e');
    }

    if (!mounted) return;

    setState(() {
      _all = data;
      _loading = false;
    });
  }

  // Sightings that have a location and match the filter
  List<Sighting> get _visible => _all
      .where((s) =>
          s.latitude != null &&
          s.longitude != null &&
          (_selectedCategory == 'All' ||
              s.type == _selectedCategory.toLowerCase()))
      .toList();

  // The selected sighting, or the newest visible one
  Sighting? get _selected {
    final v = _visible;
    if (v.isEmpty) return null;

    for (final s in v) {
      if (s.id == _selectedId) return s;
    }

    return v.first;
  }

  LatLng _pointOf(Sighting s) => LatLng(s.latitude!, s.longitude!);

  // Zoom to show all points, or centre on a single one
  void _fit(List<LatLng> pts) {
    final distinct = pts.toSet().toList();

    if (distinct.isEmpty) return;

    if (distinct.length == 1) {
      _controller.move(distinct.first, 15);
      return;
    }

    _controller.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(distinct),
        padding: const EdgeInsets.all(56),
      ),
    );
  }

  Future<void> _goToMe() async {
    final pos = await DeviceService.instance.getCurrentLocation();

    if (!mounted) return;

    if (pos == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location unavailable')),
      );
      return;
    }

    final p = LatLng(pos.latitude, pos.longitude);

    setState(() => _me = p);
    _controller.move(p, 15);
  }

  // Zoom in or out
  void _zoomBy(double delta) {
    final cam = _controller.camera;
    _controller.move(
      cam.center,
      (cam.zoom + delta).clamp(3.0, 18.0),
    );
  }

  Future<void> _openEntry(Sighting s) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SightingEntryScreen(sighting: s),
      ),
    );

    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        // Filter chips
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              buildChip('All'),
              const SizedBox(width: 8),
              buildChip('Animal'),
              const SizedBox(width: 8),
              buildChip('Plant'),
            ],
          ),
        ),

        // Real map panel
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFDDE7D6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.secondary,
                width: 2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: buildMap(),
          ),
        ),

        // Preview card of the selected sighting
        buildPreviewCard(),
      ],
    );
  }

  Widget buildMap() {
    final visible = _visible;
    final distinct = visible.map(_pointOf).toSet().toList();
    final selected = _selected;

    return Stack(
      children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter:
                distinct.length == 1 ? distinct.first : _kualaLumpur,
            initialZoom: distinct.length == 1 ? 15 : 11,
            initialCameraFit: distinct.length >= 2
                ? CameraFit.bounds(
                    bounds: LatLngBounds.fromPoints(distinct),
                    padding: const EdgeInsets.all(56),
                  )
                : null,
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // Use your real package id from android/app/build.gradle
              userAgentPackageName: 'com.example.biomori',
            ),

            MarkerLayer(
              markers: [
                for (final s in visible)
                  Marker(
                    point: _pointOf(s),
                    width: 52,
                    height: 52,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedId = s.id),
                      child: Icon(
                        Icons.location_on,
                        size: s.id == selected?.id ? 52 : 40,
                        color: s.type == 'animal'
                            ? AppColors.primary
                            : AppColors.accent,
                      ),
                    ),
                  ),

                if (_me != null)
                  Marker(
                    point: _me!,
                    width: 20,
                    height: 20,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2F80ED),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // OpenStreetMap attribution
            SimpleAttributionLayer.singleLink(
              text: 'OpenStreetMap contributors',
            ),
          ],
        ),

        // Map controls: location, zoom in and zoom out
        Positioned(
          right: 12,
          top: 12,
          child: Column(
            children: [
              FloatingActionButton.small(
                heroTag: null,
                onPressed: _goToMe,
                child: const Icon(Icons.my_location),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: null,
                onPressed: () => _zoomBy(1),
                child: const Icon(Icons.add),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: null,
                onPressed: () => _zoomBy(-1),
                child: const Icon(Icons.remove),
              ),
            ],
          ),
        ),

        // Empty state
        if (visible.isEmpty)
          Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _all.isEmpty
                      ? 'No sightings on the map yet.\nLog one to see it here.'
                      : 'No sightings with a location for this filter.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // One filter chip
  Widget buildChip(String name) {
    final bool selected = _selectedCategory == name;

    return ChoiceChip(
      label: Text(name),
      selected: selected,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textMain,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (bool value) {
        setState(() {
          _selectedCategory = name;
          _selectedId = null;
        });

        _fit(_visible.map(_pointOf).toList());
      },
    );
  }

  // Card at the bottom with details of the selected pin
  Widget buildPreviewCard() {
    final s = _selected;

    if (s == null) {
      return const Card(
        margin: EdgeInsets.all(16),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Tap a pin to see a sighting here.'),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.secondary,
                  child: Icon(
                    s.type == 'animal' ? Icons.pets : Icons.eco,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.speciesName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        formatDate(s.date.toLocal()),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _openEntry(s),
                child: const Text('View details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
