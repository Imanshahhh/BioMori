import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/species_service.dart';
import '../species.dart';

Future<Species?> showSpeciesSearch(BuildContext context, String type) {
  return showModalBottomSheet<Species>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _SpeciesSearchSheet(type: type),
  );
}

class _SpeciesSearchSheet extends StatefulWidget {
  final String type; // 'animal' or 'plant'
  const _SpeciesSearchSheet({required this.type});

  @override
  State<_SpeciesSearchSheet> createState() => _SpeciesSearchSheetState();
}

class _SpeciesSearchSheetState extends State<_SpeciesSearchSheet> {
  Timer? _debounce;
  List<SpeciesResult> _results = [];
  bool _loading = false;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _query = text.trim();
    if (_query.length < 2) {
      setState(() {
        _results = [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final q = _query;
      final r = await SpeciesService.instance.search(q);
      if (!mounted || q != _query) return;
      setState(() {
        _results = r.where((e) => e.type == widget.type).toList();
        _loading = false;
      });
    });
  }

  Species _toSpecies(SpeciesResult r) => Species(
    0,
    r.label,
    r.scientificName,
    r.type == 'plant' ? 'Plant' : 'Animal',
    r.photoUrl ?? '',
    '',
    '',
    '',
    'Not Evaluated',
  );

  Widget _thumb(SpeciesResult r) {
    const placeholder = SizedBox(
      width: 48,
      height: 48,
      child: Icon(Icons.image_not_supported),
    );
    if (r.photoUrl == null) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        r.photoUrl!,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => placeholder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_query.length < 2) {
      content = const Center(child: Text('Type at least 2 letters'));
    } else if (_results.isEmpty) {
      content = const Center(
        child: Text(
          'No results. You may be offline.\nPick from the list instead.',
          textAlign: TextAlign.center,
        ),
      );
    } else {
      content = ListView.builder(
        itemCount: _results.length,
        itemBuilder: (_, i) {
          final r = _results[i];
          return ListTile(
            leading: _thumb(r),
            title: Text(r.label),
            subtitle: Text(
              r.scientificName,
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
            onTap: () => Navigator.of(context).pop(_toSpecies(r)),
          );
        },
      );
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                autofocus: true,
                onChanged: _onChanged,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search any species...',
                ),
              ),
              const SizedBox(height: 12),
              Expanded(child: content),
              const Text('Data: iNaturalist', style: TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
