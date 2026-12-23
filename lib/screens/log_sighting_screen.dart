
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/sighting.dart';
import '../data/sighting_db.dart';
import '../services/device_service.dart';
import '../services/points_service.dart';
import '../services/place_service.dart';
import '../species.dart';
import '../theme.dart';
import '../utils/date_text.dart';
import 'species_search_sheet.dart';

class LogSightingScreen extends StatefulWidget {
  const LogSightingScreen({super.key});

  @override
  State<LogSightingScreen> createState() => _LogSightingScreenState();
}

class _LogSightingScreenState extends State<LogSightingScreen> {
  final TextEditingController _notesCtrl = TextEditingController();

  final DateTime _dateTime = DateTime.now();

  static final Species _other = Species(
    0,
    'Other species...',
    '',
    '',
    '',
    '',
    '',
    '',
    '',
  );

  int _dropVer = 0;

  String _type = 'animal';
  Species? _selectedSpecies;
  String? _photoPath;

  double? _lat;
  double? _lng;

  String? _place;
  String? _locError;

  bool _locating = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  // Fetches the current location and its place name.
  Future<void> _fetchLocation() async {
    setState(() {
      _locating = true;
      _place = null;
    });

    final pos = await DeviceService.instance.getCurrentLocation();

    if (!mounted) return;

    setState(() {
      _lat = pos?.latitude;
      _lng = pos?.longitude;
      _locError = DeviceService.instance.lastLocationError;
      _locating = false;
    });

    if (pos != null) {
      final name = await PlaceService.instance.nameFor(
        pos.latitude,
        pos.longitude,
      );

      if (!mounted) return;

      setState(() {
        _place = name;
      });
    }
  }

  // Opens the camera or gallery to select a photo.
  Future<void> _pickPhoto(bool fromCamera) async {
    try {
      final path = await DeviceService.instance.pickPhoto(
        fromCamera: fromCamera,
      );

      if (!mounted || path == null) return;

      setState(() {
        _photoPath = path;
      });
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Could not open the ${fromCamera ? 'camera' : 'gallery'}. '
        'Check the permission in Settings > Apps > BioMori.',
        isError: true,
      );
    }
  }

  // Returns only species belonging to the selected category.
  List<Species> getSpeciesForType() {
    List<Species> result = [];

    for (Species s in Species.samples) {
      if (s.category.toLowerCase() == _type) {
        result.add(s);
      }
    }

    return result;
  }

  // Displays success and error messages.
  void showMessage(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor:
            isError ? const Color(0xFFB3261E) : AppColors.primary,
      ),
    );
  }

  // Saves the sighting and awards points.
  Future<void> _save() async {
    if (_selectedSpecies == null) {
      showMessage(
        'Please select a species first',
        isError: true,
      );
      return;
    }

    if (_photoPath == null) {
      showMessage(
        'Please add a photo',
        isError: true,
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    // 50 points for a new species, 5 for an existing species.
    final List<Sighting> existing =
        await SightingDb.instance.getAll();

    bool isNewSpecies = true;

    for (Sighting s in existing) {
      if (s.speciesName == _selectedSpecies!.commonName) {
        isNewSpecies = false;
        break;
      }
    }

    final int points = PointsService.sightingPoints(
      _selectedSpecies!.commonName,
      isNewSpecies,
    );

    await SightingDb.instance.insert(
      Sighting(
        speciesName: _selectedSpecies!.commonName,
        scientificName: _selectedSpecies!.scientificName.isEmpty
            ? null
            : _selectedSpecies!.scientificName,
        type: _type,
        photoPath: _photoPath!,
        latitude: _lat,
        longitude: _lng,
        place: _place,
        notes: _notesCtrl.text.trim(),
        date: _dateTime,
      ),
    );

    if (!mounted) return;

    showMessage(
      isNewSpecies
          ? 'New species discovered! +$points points'
          : 'Sighting saved! +$points points',
    );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Sighting'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Photo area.
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.secondary,
                  width: 2,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: _photoPath == null
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo,
                            size: 40,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'No photo yet',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Image.file(
                      File(_photoPath!),
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      width: double.infinity,
                    ),
            ),
          ),

          const SizedBox(height: 12),

          // Camera and Gallery buttons.
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickPhoto(true),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickPhoto(false),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Category.
          Text(
            'Category',
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              buildChip('Animal', 'animal'),
              const SizedBox(width: 8),
              buildChip('Plant', 'plant'),
            ],
          ),

          const SizedBox(height: 16),

          // Species dropdown with search option.
          DropdownButtonFormField<Species>(
            key: ValueKey(
              '$_type-${_selectedSpecies?.commonName}-$_dropVer',
            ),
            initialValue: _selectedSpecies,
            hint: const Text('Select species'),
            isExpanded: true,
            items: [
              ...getSpeciesForType().map(
                (Species s) => DropdownMenuItem<Species>(
                  value: s,
                  child: Text(s.commonName),
                ),
              ),

              if (_selectedSpecies != null &&
                  _selectedSpecies!.id == 0)
                DropdownMenuItem<Species>(
                  value: _selectedSpecies,
                  child: Text(_selectedSpecies!.commonName),
                ),

              DropdownMenuItem<Species>(
                value: _other,
                child: const Text('Other species...'),
              ),
            ],
            onChanged: (Species? value) async {
              if (value == _other) {
                final picked = await showSpeciesSearch(
                  context,
                  _type,
                );

                if (!mounted) return;

                setState(() {
                  if (picked != null) {
                    _selectedSpecies = picked;
                  }

                  _dropVer++;
                });

                return;
              }

              setState(() {
                _selectedSpecies = value;
              });
            },
          ),

          const SizedBox(height: 16),

          // Location and date.
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.location_on,
                    color: AppColors.primary,
                  ),
                  title: const Text('Location'),
                  subtitle: Text(
                    _locating
                        ? 'Getting location...'
                        : _lat == null
                            ? _locError ?? 'Location unavailable'
                            : '${_place == null ? '' : '$_place\n'}'
                                '${_lat!.toStringAsFixed(5)}, '
                                '${_lng!.toStringAsFixed(5)}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _locating ? null : _fetchLocation,
                  ),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(
                    Icons.access_time,
                    color: AppColors.primary,
                  ),
                  title: const Text('Date and time'),
                  subtitle: Text(formatDate(_dateTime)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Notes.
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              alignLabelWithHint: true,
            ),
          ),

          const SizedBox(height: 24),

          // Save button.
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _saving ? 'Saving...' : 'Save Sighting',
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Category chip.
  Widget buildChip(String label, String value) {
    final bool selected = _type == value;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.textMain,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (bool isSelected) {
        setState(() {
          _type = value;
          _selectedSpecies = null;
          _dropVer++;
        });
      },
    );
  }
}
