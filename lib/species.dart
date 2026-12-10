class Species {
  int id;
  String commonName;
  String scientificName;
  String category; // 'Animal' or 'Plant'
  String imageUrl; // asset path, will add the photos later
  String description;
  String habitat;
  String fact;
  String conservationStatus;

  Species(
    this.id,
    this.commonName,
    this.scientificName,
    this.category,
    this.imageUrl,
    this.description,
    this.habitat,
    this.fact,
    this.conservationStatus,
  );

  // Sample data
  static List<Species> samples = [
    Species(
      1,
      'Asian Water Monitor',
      'Varanus salvator',
      'Animal',
      'assets/images/water_monitor.jpg',
      'A large lizard that is common near rivers and drains.',
      'Rivers, lakes and mangroves',
      'It is a strong swimmer and can stay underwater for a long time.',
      'Least Concern',
    ),
    Species(
      2,
      'Smooth-coated Otter',
      'Lutrogale perspicillata',
      'Animal',
      'assets/images/otter.jpg',
      'A social otter that hunts fish in groups.',
      'Rivers, ponds and wetlands',
      'Otter families can be seen swimming together in city parks.',
      'Vulnerable',
    ),
    Species(
      3,
      'Plantain Squirrel',
      'Callosciurus notatus',
      'Animal',
      'assets/images/squirrel.jpg',
      'A small squirrel that is often seen in gardens and parks.',
      'Parks, gardens and forests',
      'It eats fruits, seeds and sometimes insects.',
      'Least Concern',
    ),
    Species(
      4,
      'Rain Tree',
      'Samanea saman',
      'Plant',
      'assets/images/rain_tree.jpg',
      'A big shade tree with a wide, umbrella-shaped crown.',
      'Roadsides and parks',
      'Its leaves fold up at night and when it rains.',
      'Least Concern',
    ),
  ];
}