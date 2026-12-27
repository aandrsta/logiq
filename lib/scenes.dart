import 'dart:math';

// Coordinates in the fixed 160 × 90 pixel space of each illustration.
typedef Spot = (int, int, String);
typedef Scene = ({String name, int sky, List<Spot> changes});
const originalScenes = <Scene>[
  (
    name: 'Pasar malam',
    sky: 0,
    changes: [(25, 22, 'moon'), (87, 48, 'awning'), (131, 74, 'cart')],
  ),
  (
    name: 'Kebun atap',
    sky: 1,
    changes: [(128, 18, 'sun'), (44, 50, 'tree'), (97, 74, 'flower')],
  ),
  (
    name: 'Bengkel robot',
    sky: 2,
    changes: [(36, 18, 'clock'), (111, 48, 'bot'), (50, 75, 'crate')],
  ),
  (
    name: 'Pelabuhan bulan',
    sky: 3,
    changes: [
      (112, 15, 'moon'),
      (24, 39, 'tower'),
      (74, 51, 'boat'),
      (128, 72, 'boat'),
      (35, 76, 'fish'),
    ],
  ),
  (
    name: 'Festival layang-layang',
    sky: 4,
    changes: [
      (36, 17, 'kite'),
      (132, 28, 'kite'),
      (71, 40, 'cloud'),
      (23, 68, 'tree'),
      (102, 73, 'cart'),
    ],
  ),
  (
    name: 'Stasiun bintang',
    sky: 5,
    changes: [
      (80, 16, 'clock'),
      (130, 33, 'flag'),
      (24, 49, 'train'),
      (81, 68, 'bot'),
      (141, 75, 'crate'),
    ],
  ),
  (
    name: 'Perkemahan pinus',
    sky: 6,
    changes: [
      (19, 15, 'moon'),
      (94, 16, 'star'),
      (140, 43, 'tree'),
      (47, 39, 'flag'),
      (25, 71, 'tent'),
      (78, 72, 'fire'),
      (119, 74, 'crate'),
    ],
  ),
  (
    name: 'Desa mesin',
    sky: 7,
    changes: [
      (43, 14, 'cloud'),
      (136, 17, 'sun'),
      (19, 44, 'tower'),
      (87, 40, 'clock'),
      (136, 68, 'bot'),
      (55, 74, 'cart'),
      (99, 76, 'flower'),
    ],
  ),
  (
    name: 'Karnaval awan',
    sky: 8,
    changes: [
      (22, 20, 'star'),
      (77, 14, 'kite'),
      (135, 25, 'cloud'),
      (44, 47, 'awning'),
      (103, 46, 'flag'),
      (24, 76, 'bot'),
      (119, 74, 'fire'),
    ],
  ),
];

// Additional objects in each original backdrop. Old saves keep IDs 0–8.
const extras = <List<Spot>>[
  [
    (19, 48, 'awning'),
    (53, 48, 'awning'),
    (121, 48, 'awning'),
    (53, 74, 'bot'),
    (89, 75, 'crate'),
    (149, 17, 'star'),
  ],
  [
    (14, 49, 'tree'),
    (73, 49, 'tree'),
    (106, 49, 'tree'),
    (144, 49, 'tree'),
    (24, 74, 'flower'),
    (58, 74, 'flower'),
    (135, 74, 'flower'),
    (55, 18, 'cloud'),
  ],
  [
    (32, 46, 'bot'),
    (73, 46, 'bot'),
    (83, 75, 'crate'),
    (111, 75, 'crate'),
    (140, 75, 'crate'),
    (98, 15, 'clock'),
  ],
  [(60, 19, 'star'), (143, 38, 'tower'), (88, 77, 'fish'), (15, 14, 'cloud')],
  [(88, 13, 'sun'), (54, 70, 'tree'), (136, 72, 'bot'), (16, 39, 'flag')],
  [(16, 17, 'cloud'), (31, 76, 'crate'), (99, 49, 'train'), (105, 18, 'star')],
  [(13, 47, 'tree'), (78, 47, 'tree'), (106, 47, 'tree')],
  [(51, 46, 'tower'), (115, 43, 'tower'), (16, 74, 'bot')],
  [(75, 47, 'awning'), (136, 48, 'awning'), (69, 74, 'cart')],
];
List<Spot> objects(int sky) => [...originalScenes[sky].changes, ...extras[sky]];
Scene variant(int id, int seed) {
  if (id < 9) return originalScenes[id];
  final sky = (id - 9) % 9, level = (id - 9) ~/ 9;
  final pool = objects(sky)..shuffle(Random(seed));
  return (
    name: originalScenes[sky].name,
    sky: sky,
    changes: pool.take(3 + level * 2).toList(),
  );
}

final scenes = [for (int i = 0; i < 36; i++) variant(i, 0)];
int sceneLevel(int id) => id < 9 ? id ~/ 3 : (id - 9) ~/ 9;

int hitSpot(Scene scene, double x, double y) {
  double best = 1;
  int result = -1;
  for (final (i, (sx, sy, _)) in scene.changes.indexed) {
    final radius = scene.changes.length == 7 ? 10.0 : 15.0;
    final dx = (x * 160 - sx) / radius, dy = (y * 90 - sy) / radius;
    final distance = dx * dx + dy * dy;
    if (distance <= best) {
      result = i;
      best = distance;
    }
  }
  return result;
}
