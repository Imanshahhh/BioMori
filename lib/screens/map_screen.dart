import 'package:material_ui/material_ui.dart';
import '../theme.dart';

// Sample sightings for the demo map (no database, no GPS)
const List<String> mapNames = [
  'Smooth-coated Otter',
  'Common Myna',
  'Rain Tree',
  'Asian Water Monitor',
  'Hibiscus',
];
const List<String> mapTypes = ['Animal', 'Animal', 'Plant', 'Animal', 'Plant'];
const List<String> mapDates = [
  '10 Dec 2026',
  '9 Dec 2026',
  '9 Dec 2026',
  '8 Dec 2026',
  '7 Dec 2026',
];
const List<String> mapPlaces = [
  'Lake gardens',
  'City park',
  'Botanical garden',
  'Riverbank',
  'Neighbourhood garden',
];

// Where each pin sits on the map panel (0.0 = left/top, 1.0 = right/bottom)
const List<double> pinX = [0.20, 0.72, 0.42, 0.82, 0.28];
const List<double> pinY = [0.25, 0.30, 0.62, 0.78, 0.82];

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String _selectedCategory = 'All';
  int _selectedIndex = 0; // which pin is selected

  // Is this pin shown with the current filter?
  bool isVisible(int index) {
    return _selectedCategory == 'All' || mapTypes[index] == _selectedCategory;
  }

  // Finds the first pin that matches the filter
  int firstVisibleIndex() {
    for (int i = 0; i < mapNames.length; i++) {
      if (isVisible(i)) {
        return i;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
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

        // Map panel (placeholder)
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFDDE7D6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.secondary, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double w = constraints.maxWidth;
                final double h = constraints.maxHeight;

                // Everything is drawn on top of each other in this list
                List<Widget> layers = [
                  // Two "roads"
                  Positioned(
                    left: 0,
                    right: 0,
                    top: h * 0.45,
                    height: 14,
                    child: Container(color: const Color(0x99FFFFFF)),
                  ),
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: w * 0.55,
                    width: 14,
                    child: Container(color: const Color(0x99FFFFFF)),
                  ),
                  // Label
                  const Positioned(
                    top: 8,
                    right: 12,
                    child: Text(
                      'Map preview',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  // Current location (blue dot)
                  Positioned(
                    left: w * 0.5 - 10,
                    top: h * 0.5 - 10,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2F80ED),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
                ];

                // Add one pin for each visible sighting
                for (int i = 0; i < mapNames.length; i++) {
                  if (!isVisible(i)) {
                    continue;
                  }
                  final bool selected = i == _selectedIndex;
                  final double size = selected ? 52 : 40;
                  layers.add(
                    Positioned(
                      left: w * pinX[i] - size / 2,
                      top: h * pinY[i] - size,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedIndex = i;
                          });
                        },
                        child: Icon(
                          Icons.location_on,
                          size: size,
                          color: mapTypes[i] == 'Animal'
                              ? AppColors.primary
                              : AppColors.accent,
                        ),
                      ),
                    ),
                  );
                }

                return Stack(children: layers);
              },
            ),
          ),
        ),

        // Preview card of the selected sighting
        buildPreviewCard(),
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
          _selectedIndex = firstVisibleIndex(); // keep a valid selection
        });
      },
    );
  }

  // Card at the bottom with details of the selected pin
  Widget buildPreviewCard() {
    final int i = _selectedIndex;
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
                    mapTypes[i] == 'Animal' ? Icons.pets : Icons.eco,
                    color: AppColors.textMain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mapNames[i],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${mapDates[i]} - ${mapPlaces[i]}',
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
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Detail screen coming soon')),
                  );
                },
                child: const Text('View details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}