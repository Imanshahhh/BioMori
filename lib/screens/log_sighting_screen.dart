import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../data/sighting.dart';
import '../data/sighting_db.dart';
import '../services/device_service.dart';

class LogSightingScreen extends StatefulWidget {
  const LogSightingScreen({super.key});

  @override
  State<LogSightingScreen> createState() => _LogSightingScreenState();
}

class _LogSightingScreenState extends State<LogSightingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _type = 'animal';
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
    _nameCtrl.dispose();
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_photoPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a photo')),
      );
      return;
    }
    setState(() => _saving = true);
    await SightingDb.instance.insert(Sighting(
      speciesName: _nameCtrl.text.trim(),
      type: _type,
      photoPath: _photoPath!,
      latitude: _lat,
      longitude: _lng,
      notes: _notesCtrl.text.trim(),
      date: DateTime.now(),
    ));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sighting saved')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log Sighting')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo preview
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: _photoPath == null
                    ? const Center(child: Text('No photo yet'))
                    : Image.file(File(_photoPath!), fit: BoxFit.cover),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickPhoto(true),
                      icon: const Icon(Icons.camera_alt),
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
              const SizedBox(height: 16),

              // Species name
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Species name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a species name'
                    : null,
              ),
              const SizedBox(height: 16),

              // Animal or plant
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                      value: 'animal',
                      label: Text('Animal'),
                      icon: Icon(Icons.pets)),
                  ButtonSegment(
                      value: 'plant',
                      label: Text('Plant'),
                      icon: Icon(Icons.park)),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              const SizedBox(height: 16),

              // Location
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(_locating
                      ? 'Getting location...'
                      : _lat == null
                          ? 'Location unavailable'
                          : '${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _locating ? null : _fetchLocation,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save),
                label: Text(_saving ? 'Saving...' : 'Save sighting'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}