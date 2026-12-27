import 'dart:math';

import 'games.dart';

void flip(List board, int n, int i) {
  for (final j in [i, ...neighbors(i, n)]) {
    board[j] ^= 1;
  }
}

bool trivial(List board, int n) {
  if (!board.contains(1)) return true;
  for (int i = 0; i < board.length; i++) {
    final copy = [...board];
    flip(copy, n, i);
    if (!copy.contains(1)) return true;
  }
  return false;
}

void setupLights(Round s, Random r) {
  final n = 3 + s.level;
  final board = List.filled(n * n, 0);
  final cells = List.generate(n * n, (i) => i);
  late List<int> solution;
  do {
    board.fillRange(0, n * n, 0);
    solution = (cells..shuffle(r))
        .take([3, 6, 11][s.level] + r.nextInt(2))
        .toList();
    for (final i in solution) {
      flip(board, n, i);
    }
  } while (trivial(board, n));
  s.data.addAll({
    'size': n,
    'tiles': board,
    'initial': [...board],
    'solution': solution,
    'undo': <int>[],
  });
}

int rotateMask(int mask) => ((mask << 1) & 15) | (mask >> 3);

Set<int> powered(List tiles, int n, int source) {
  final lit = {source}, queue = [source];
  while (queue.isNotEmpty) {
    final i = queue.removeLast();
    for (final j in neighbors(i, n)) {
      if (tiles[i] & direction(j - i, n) != 0 &&
          tiles[j] & direction(i - j, n) != 0 &&
          lit.add(j)) {
        queue.add(j);
      }
    }
  }
  return lit;
}

// Routes use row-major cell numbers before rotation and reflection.
void setupSignal(Round s, Random r) {
  final n = 3 + s.level;
  final paths = [
    [
      [0, 1, 4, 3, 6, 7, 8, 5, 2],
    ],
    [
      [0, 4, 8, 9, 5, 1, 2, 3, 7],
      [5, 6, 10, 14, 13, 12],
      [10, 11, 15],
    ],
    [
      [0, 5, 6, 1, 2, 7, 12, 11, 10, 15, 20],
      [7, 8, 3, 4, 9, 14, 13, 18, 19, 24],
      [11, 16, 21, 22, 17],
      [18, 23],
    ],
  ][s.level];
  final turns = r.nextInt(4), mirror = r.nextBool();
  int orient(int cell) {
    int x = cell % n, y = cell ~/ n;
    if (mirror) x = n - 1 - x;
    for (int i = 0; i < turns; i++) {
      (x, y) = (n - 1 - y, x);
    }
    return y * n + x;
  }

  final solution = List.filled(n * n, 0);
  for (final path in paths) {
    for (int i = 1; i < path.length; i++) {
      final a = orient(path[i - 1]), b = orient(path[i]);
      solution[a] |= direction(b - a, n);
      solution[b] |= direction(a - b, n);
    }
  }
  final source = orient(0);
  final receivers = [for (final route in paths) orient(route.last)];
  final board = [...solution];
  do {
    for (int i = 0; i < board.length; i++) {
      for (int k = r.nextInt(4); k > 0; k--) {
        board[i] = rotateMask(board[i]);
      }
    }
  } while (receivers.every(powered(board, n, source).contains));
  s.data.addAll({
    'size': n,
    'tiles': board,
    'solution': solution,
    'source': source,
    'receivers': receivers,
  });
}

extension Circuit on Round {
  List get receivers => data['receivers'];
  Set<int> get lit => powered(tiles, size, data['source']);
  void turn(int i) {
    if (done || i < 0 || i >= tiles.length || tiles[i] == 15) return;
    tiles[i] = rotateMask(tiles[i]);
    data['moves']++;
    data['done'] = lit.containsAll(receivers);
  }

  void press(int i) {
    if (done || i < 0 || i >= tiles.length) return;
    flip(tiles, size, i);
    data['undo'].add(i);
    data['moves']++;
    data['done'] = !tiles.contains(1);
  }

  void undoLight() {
    if (done || data['undo'].isEmpty) return;
    flip(tiles, size, data['undo'].removeLast());
    data['moves']--;
  }

  void restartLights() {
    if (done) return;
    data['tiles'] = [...data['initial']];
    data['moves'] = 0;
    data['undo'].clear();
  }

  bool get validCircuit {
    final List solution = data['solution'];
    bool cell(dynamic i) => i is int && i >= 0 && i < size * size;
    if (size != level + 3 || tiles.length != size * size) return false;
    if (game == Game.lights) {
      final List undo = data['undo'];
      final original = List.filled(tiles.length, 0);
      if (!solution.every(cell) ||
          !undo.every(cell) ||
          data['moves'] != undo.length) {
        return false;
      }
      for (final i in solution) {
        flip(original, size, i);
      }
      final List initial = data['initial'];
      if (initial.length != tiles.length ||
          !initial.indexed.every((e) => e.$2 == original[e.$1]) ||
          trivial(original, size)) {
        return false;
      }
      for (final i in undo) {
        flip(original, size, i);
      }
      return tiles.contains(1) &&
          tiles.indexed.every((e) => e.$2 is int && e.$2 == original[e.$1]);
    }
    final source = data['source'];
    return cell(source) &&
        receivers.length == [1, 3, 4][level] &&
        receivers.every(cell) &&
        !receivers.contains(source) &&
        receivers.toSet().length == receivers.length &&
        solution.length == tiles.length &&
        solution.every((v) => v is int && v > 0 && v <= 15) &&
        solution.indexed.every((e) {
          int mask = e.$2;
          for (int k = 0; k < 4; k++) {
            if (tiles[e.$1] is int && mask == tiles[e.$1]) return true;
            mask = rotateMask(mask);
          }
          return false;
        }) &&
        powered(solution, size, source).containsAll(receivers) &&
        !lit.containsAll(receivers);
  }
}
