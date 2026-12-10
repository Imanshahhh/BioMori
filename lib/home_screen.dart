import 'package:material_ui/material_ui.dart';
import 'theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample values for now. Later they will come from the database.
    final int points = 120;
    final int animalsCollected = 3;
    final int plantsCollected = 1;
    final int totalSpecies = 20;
    final int collected = animalsCollected + plantsCollected;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Greeting
        Text(
          'Hi, Explorer!',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'What will you discover today?',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),

        // Progress card
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your progress',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '$points pts',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: collected / totalSpecies,
                  minHeight: 10,
                  color: AppColors.primary,
                  backgroundColor: AppColors.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 8),
                Text(
                  '$collected / $totalSpecies species discovered',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.pets, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text('Animals $animalsCollected'),
                    const SizedBox(width: 24),
                    const Icon(Icons.eco, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text('Plants $plantsCollected'),
                  ],
                ),
              ],
            ),
          ),
        ),

                const SizedBox(height: 16),

        // Main action button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              // Placeholder
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Log Sighting screen coming soon')),
              );
            },
            icon: const Icon(Icons.add_a_photo),
            label: const Text('Log a Sighting'),
          ),
        ),
      ],
    );
  }
}