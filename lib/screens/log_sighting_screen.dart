
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../data/sighting.dart';
import '../data/sighting_db.dart';
import '../services/device_service.dart';
import '../services/points_service.dart';
import '../species.dart';
import '../theme.dart';

class LogSightingScreen extends StatefulWidget {
  const LogSightingScreen({super.key});

  @override
  State<LogSightingScreen> createState() => _LogSightingScreenState();
}

class _LogSightingScreenState extends State<LogSightingScreen> {
  final TextEditingController _notesCtrl = TextEditingController();
  final DateTime _dateTime = DateTime.now();

  String _type = 'animal'; // 'animal' or 'plant'
  Species? _selectedSpecies; // null means nothing selected yet
  String? _photoPath;
  double? _lat;
  double? _lng;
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

  Future<void> _fetchLocation() async {
    setState(() => _locating = true);
    final pos = await DeviceService.instance.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _lat = pos?.latitude;
      _lng = pos?.longitude;
      _locating = false;
    });
  }

  Future<void> _pickPhoto(bool fromCamera) async {
    final path =
        await DeviceService.instance.pickPhoto(fromCamera: fromCamera);
    if (!mounted || path == null) return;
    setState(() => _photoPath = path);
  }

  // Returns only the species of the selected category
  List<Species> getSpeciesForType() {
    List<Species> result = [];
    for (Species s in Species.samples) {
      if (s.category.toLowerCase() == _type) {
        result.add(s);
      }
    }
    return result;
  }

  // Turns the date into text, for example: 10 Dec 2026, 1:24 PM
  String getDateText() {
    List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    int hour12 = _dateTime.hour % 12 == 0 ? 12 : _dateTime.hour % 12;
    String minute = _dateTime.minute.toString().padLeft(2, '0');
    String ampm = _dateTime.hour >= 12 ? 'PM' : 'AM';
    return '${_dateTime.day} ${months[_dateTime.month - 1]} ${_dateTime.year}, $hour12:$minute $ampm';
  }

  // Shows a short message at the bottom (red for errors, green otherwise)
  void showMessage(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor:
            isError ? const Color(0xFFB3261E) : AppColors.primary,
      ),
    );
  }

  Future<void> _save() async {
    if (_selectedSpecies == null) {
      showMessage('Please select a species first', isError: true);
      return;
    }
    if (_photoPath == null) {
      showMessage('Please add a photo', isError: true);
      return;
    }
    setState(() => _saving = true);

    // Points: 50 for a new species, 5 for a species you already have
    final List<Sighting> existing = await SightingDb.instance.getAll();
    bool isNewSpecies = true;
    for (Sighting s in existing) {
      if (s.speciesName == _selectedSpecies!.commonName) {
        isNewSpecies = false;
      }
    }

    final int points =
        PointsService.sightingPoints(_selectedSpecies!.commonName, isNewSpecies);

    await SightingDb.instance.insert(Sighting(
      speciesName: _selectedSpecies!.commonName,
      type: _type,
      photoPath: _photoPath!,
      latitude: _lat,
      longitude: _lng,
      notes: _notesCtrl.text.trim(),
      date: _dateTime,
    ));

    if (!mounted) return;

    showMessage(isNewSpecies
        ? 'New species discovered! +$points points'
        : 'Sighting saved! +$points points');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log Sighting')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Photo area
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.secondary, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: _photoPath == null
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo,
                              size: 40, color: AppColors.textSecondary),
                          SizedBox(height: 8),
                          Text(
                            'No photo yet',
                            style: TextStyle(
                                color: AppColors.textSecondary),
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

          // Camera and Gallery buttons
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

          // Category chips
          Text('Category', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              buildChip('Animal', 'animal'),
              const SizedBox(width: 8),
              buildChip('Plant', 'plant'),
            ],
          ),
          const SizedBox(height: 16),

          // Species dropdown
          // The key makes the dropdown reset when the category changes
          DropdownButtonFormField<Species>(
            key: ValueKey(_type),
            hint: const Text('Select species'),
            isExpanded: true,
            items: getSpeciesForType().map((Species s) {
              return DropdownMenuItem<Species>(
                value: s,
                child: Text(s.commonName),
              );
            }).toList(),
            onChanged: (Species? value) {
              setState(() {
                _selectedSpecies = value;
              });
            },
          ),
          const SizedBox(height: 16),

          // Location and date
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading:
                      const Icon(Icons.location_on, color: AppColors.primary),
                  title: const Text('Location'),
                  subtitle: Text(_locating
                      ? 'Getting location...'
                      : _lat == null
                          ? 'Location unavailable'
                          : '${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _locating ? null : _fetchLocation,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.access_time, color: AppColors.primary),
                  title: const Text('Date and time'),
                  subtitle: Text(getDateText()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Notes
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save Sighting'),
            ),
          ),
        ],
      ),
    );
  }

  // One category chip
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
          _selectedSpecies = null; // old choice no longer matches
        });
      },
    );
  }
}
