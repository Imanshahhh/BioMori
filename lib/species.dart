class Species {
  int id;
  String commonName;
  String scientificName;
  String category; // 'Animal' or 'Plant'
  String imageUrl; // asset path, we will add the photos later
  String description;
  String habitat;
  String fact;
  String conservationStatus;
  String localRarity; // 'Common', 'Uncommon' or 'Rare' (how likely a user is to see it)

  Species(
    this.id,
    this.commonName,
    this.scientificName,
    this.category,
    this.imageUrl,
    this.description,
    this.habitat,
    this.fact,
    this.conservationStatus, [
    this.localRarity = 'Common',
  ]);

  // Draft sample data (20 species)
  static List<Species> samples = [
    Species(
      1,
      'Asian Water Monitor',
      'Varanus salvator',
      'Animal',
      'assets/images/water_monitor.jpg',
      'A large lizard that is common near rivers and drains.',
      'Rivers, lakes and mangroves',
      'It is one of the largest lizards in Southeast Asia.',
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
      'Otters live in family groups.',
      'Vulnerable',
      'Uncommon',
    ),

    Species(
      3,
      'Plantain Squirrel',
      'Callosciurus notatus',
      'Animal',
      'assets/images/squirrel.jpg',
      'A small squirrel often seen in gardens and parks.',
      'Parks, gardens and forests',
      'It eats fruits, seeds and sometimes insects.',
      'Least Concern',
    ),

    Species(
      4,
      'Long-tailed Macaque',
      'Macaca fascicularis',
      'Animal',
      'assets/images/macaque.jpg',
      'A monkey that lives in large groups near forests and parks.',
      'Forests, mangroves and parks',
      'Macaques are good swimmers.',
      'Endangered',
    ),

    Species(
      5,
      'Common Myna',
      'Acridotheres tristis',
      'Animal',
      'assets/images/myna.jpg',
      'A brown bird with a yellow beak, common in towns.',
      'Towns, cities and farmland',
      'It is often seen walking on the ground in pairs.',
      'Least Concern',
    ),

    Species(
      6,
      'Rock Pigeon',
      'Columba livia',
      'Animal',
      'assets/images/pigeon.jpg',
      'A grey city bird that lives close to people.',
      'Cities and buildings',
      'City pigeons come from wild birds that nested on cliffs.',
      'Least Concern',
    ),

    Species(
      7,
      'Asian Koel',
      'Eudynamys scolopaceus',
      'Animal',
      'assets/images/koel.jpg',
      'A large cuckoo with a loud, rising call.',
      'Parks, gardens and forest edges',
      'Koels lay their eggs in the nests of other birds.',
      'Least Concern',
      'Uncommon',
    ),

    Species(
      8,
      'Common Sun Skink',
      'Eutropis multifasciata',
      'Animal',
      'assets/images/skink.jpg',
      'A small shiny lizard that loves to bask in the sun.',
      'Gardens, walls and open ground',
      'It moves very fast when disturbed.',
      'Least Concern',
    ),

    Species(
      9,
      'Common Mormon',
      'Papilio polytes',
      'Animal',
      'assets/images/mormon.jpg',
      'A black butterfly with white patches.',
      'Gardens and forest edges',
      'Some females copy the look of other butterflies.',
      'Not Evaluated',
      'Uncommon',
    ),

    Species(
      10,
      'Oriental Magpie-Robin',
      'Copsychus saularis',
      'Animal',
      'assets/images/magpie_robin.jpg',
      'A black and white garden bird that sings beautifully.',
      'Gardens and parks',
      'It often holds its tail upright.',
      'Least Concern',
    ),

    Species(
      11,
      'Rain Tree',
      'Samanea saman',
      'Plant',
      'assets/images/rain_tree.jpg',
      'A big shade tree with a wide, umbrella-shaped crown.',
      'Roadsides and parks',
      'Its leaves fold up at night and when it rains.',
      'Least Concern',
    ),

    Species(
      12,
      'Angsana',
      'Pterocarpus indicus',
      'Plant',
      'assets/images/angsana.jpg',
      'A tall tree with small yellow flowers.',
      'Roadsides and parks',
      'It is often planted along roads for shade.',
      'Endangered',
    ),

    Species(
      13,
      'Yellow Flame Tree',
      'Peltophorum pterocarpum',
      'Plant',
      'assets/images/yellow_flame.jpg',
      'A shade tree covered in yellow flowers when it blooms.',
      'Roadsides and parks',
      'Its fallen petals can cover the ground in yellow.',
      'Least Concern',
    ),

    Species(
      14,
      'Coconut Palm',
      'Cocos nucifera',
      'Plant',
      'assets/images/coconut.jpg',
      'A tall palm that grows near the coast.',
      'Coasts and gardens',
      'Coconuts can float across the sea.',
      'Not Evaluated',
    ),

    Species(
      15,
      'Banana Plant',
      'Musa acuminata',
      'Plant',
      'assets/images/banana.jpg',
      'A large plant with very big leaves and fruit.',
      'Gardens and forest edges',
      'It is not a tree. The stem is made of leaf bases.',
      'Least Concern',
    ),

    Species(
      16,
      'Hibiscus',
      'Hibiscus rosa-sinensis',
      'Plant',
      'assets/images/hibiscus.jpg',
      'A shrub with large red flowers.',
      'Gardens and roadsides',
      'It is the national flower of Malaysia (Bunga Raya).',
      'Not Evaluated',
    ),

    Species(
      17,
      'Bougainvillea',
      'Bougainvillea glabra',
      'Plant',
      'assets/images/bougainvillea.jpg',
      'A climbing plant with bright pink or purple colours.',
      'Gardens and fences',
      'The colourful parts are leaves, not petals.',
      'Least Concern',
    ),

    Species(
      18,
      'Frangipani',
      'Plumeria rubra',
      'Plant',
      'assets/images/frangipani.jpg',
      'A small tree with sweet-smelling white and yellow flowers.',
      'Gardens and temples',
      'Its flowers smell strongest in the evening.',
      'Least Concern',
    ),

    Species(
      19,
      'Mango Tree',
      'Mangifera indica',
      'Plant',
      'assets/images/mango.jpg',
      'A big fruit tree with dense green leaves.',
      'Gardens and villages',
      'A mango tree can live for many decades.',
      'Data Deficient',
    ),

    Species(
      20,
      'Common Bamboo',
      'Bambusa vulgaris',
      'Plant',
      'assets/images/bamboo.jpg',
      'A tall plant that grows in thick clumps.',
      'Riverbanks and gardens',
      'Bamboo is a type of grass.',
      'Not Evaluated',
    ),

    Species(
      21,
      'Malayan Tapir',
      'Tapirus indicus',
      'Animal',
      'assets/images/tapir.jpg',
      'A black and white animal with a long, bendy snout.',
      'Tropical rainforests',
      'Baby tapirs are born brown with white stripes and spots.',
      'Endangered',
      'Rare',
    ),

    Species(
      22,
      'Sunda Pangolin',
      'Manis javanica',
      'Animal',
      'assets/images/pangolin.jpg',
      'A shy animal covered in scales that curls into a ball when scared.',
      'Forests, plantations and forest edges',
      'It is the only mammal covered in scales.',
      'Critically Endangered',
      'Rare',
    ),

    Species(
      23,
      'Rhinoceros Hornbill',
      'Buceros rhinoceros',
      'Animal',
      'assets/images/hornbill.jpg',
      'A large black bird with a bright orange horn on its beak.',
      'Lowland and hill rainforests',
      'The female stays sealed inside a tree hole while the male brings food.',
      'Vulnerable',
      'Rare',
    ),

    Species(
      24,
      'Bornean Orangutan',
      'Pongo pygmaeus',
      'Animal',
      'assets/images/orangutan.jpg',
      'A big red-haired ape that spends most of its life in the trees.',
      'Rainforests and peat swamp forests in Borneo',
      'Orangutan means "person of the forest" in Malay.',
      'Critically Endangered',
      'Rare',
    ),

    Species(
      25,
      'Rajah Pitcher Plant',
      'Nepenthes rajah',
      'Plant',
      'assets/images/rajah_pitcher.jpg',
      'A giant pitcher plant with jug-shaped cups that trap insects.',
      'Mountain forests of Sabah, Borneo',
      'It grows only on Mount Kinabalu and nearby Mount Tambuyukon.',
      'Endangered',
      'Rare',
    ),

    Species(
      26,
      "Rothschild's Slipper Orchid",
      'Paphiopedilum rothschildianum',
      'Plant',
      'assets/images/slipper_orchid.jpg',
      'A rare orchid with long, spreading petals and a pouch-shaped lip.',
      'Mountain forests and rocky slopes in Sabah, Borneo',
      'It can take around 15 years to flower when grown from seed.',
      'Endangered',
      'Rare',
    ),
  ];
}
