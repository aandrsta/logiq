// Coordinates in the fixed 160 × 90 pixel space of each illustration.
typedef Spot = (int, int, String);
typedef Scene = ({String name, int sky, List<Spot> changes});
const scenes = <Scene>[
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

int hitSpot(Scene scene, double x, double y) {
  double best = 1;
  int result = -1;
  for (final (i, (sx, sy, _)) in scene.changes.indexed) {
    final dx = (x * 160 - sx) / 16, dy = (y * 90 - sy) / 15;
    final distance = dx * dx + dy * dy;
    if (distance <= best) {
      result = i;
      best = distance;
    }
  }
  return result;
}
