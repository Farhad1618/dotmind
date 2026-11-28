import 'dart:math' as math;
import 'dart:typed_data';

import 'grid.dart';
import 'pattern.dart';
import 'shapes.dart';

const List<(int, int, int)> _fork = [
  (3, 7, 0),
  (4, 7, 0),
  (3, 6, 1),
  (4, 6, 1),
  (3, 5, 2),
  (4, 5, 2),
  (2, 4, 3),
  (5, 4, 3),
  (1, 3, 4),
  (6, 3, 4),
  (1, 2, 5),
  (6, 2, 5),
  (0, 1, 6),
  (2, 1, 6),
  (5, 1, 6),
  (7, 1, 6),
  (0, 0, 7),
  (2, 0, 7),
  (5, 0, 7),
  (7, 0, 7),
];
const double _forkStep = 0.14;
const int _forkGrown = 11;
const int _forkCycle = 14;

final List<Cell> _spiralPath = () {
  final p = <Cell>[];
  var x0 = 0;
  var y0 = 0;
  var x1 = 7;
  var y1 = 7;
  while (x0 <= x1 && y0 <= y1) {
    for (var x = x0; x <= x1; x++) {
      p.add((x, y0));
    }
    for (var y = y0 + 1; y <= y1; y++) {
      p.add((x1, y));
    }
    for (var x = x1 - 1; x >= x0; x--) {
      p.add((x, y1));
    }
    for (var y = y1 - 1; y > y0; y--) {
      p.add((x0, y));
    }
    x0++;
    y0++;
    x1--;
    y1--;
  }
  return List<Cell>.unmodifiable(p);
}();
const double _spiralStep = 0.045;
const int _spiralTail = 10;
const int _spiralRest = 12;

void ember(double t, Float32List o, PatternContext ctx) {
  final hx = gridCenter + 2.4 * math.sin(t * 1.3);
  final hy = gridCenter + 2.4 * math.sin(t * 1.9 + 1);
  for (var i = 0; i < cellCount; i++) {
    final dx = cellX(i) - hx;
    final dy = cellY(i) - hy;
    final wave = math.max(0.0, math.sin(t * (2 + hash(i, 1) * 3) + hash(i, 2) * tau));
    final flick = powInt(wave, 6) * 0.75;
    o[i] = math.min(1.5, 0.12 + flick + 1.35 * math.exp(-(dx * dx + dy * dy) / 1.1));
  }
}

void orbit(double t, Float32List o, PatternContext ctx) {
  final head = t * tau / 1.5;
  for (var i = 0; i < cellCount; i++) {
    final dx = cellX(i) - gridCenter;
    final dy = cellY(i) - gridCenter;
    if ((hypot(dx, dy) - 3.1).abs() > 0.75) {
      o[i] = 0;
      continue;
    }
    o[i] = 0.22 + 1.25 * math.exp(-wrapAngle(head - math.atan2(dy, dx)) * 1.1);
  }
}

void serpent(double t, Float32List o, PatternContext ctx) {
  clear(o);
  trail(o, serpentPath, t * 11, 9, 0.78);
}

void pulse(double t, Float32List o, PatternContext ctx) {
  for (var x = 0; x < gridSize; x++) {
    final h = 1 + 6.5 * (0.5 + 0.5 * math.sin(t * 3.1 + x * 0.8) * math.cos(t * 1.3 - x * 0.35));
    for (var y = 0; y < gridSize; y++) {
      final up = 7 - y;
      o[cellAt(x, y)] = up < h - 1 ? 0.7 : (up < h ? 1.4 : 0);
    }
  }
}

void fork(double t, Float32List o, PatternContext ctx) {
  clear(o);
  final g = mod(t / _forkStep, _forkCycle.toDouble());
  final front = g.floor();
  final fade = g >= _forkGrown ? (_forkCycle - g) / (_forkCycle - _forkGrown) : 1.0;
  for (final (x, y, d) in _fork) {
    if (d > front) continue;
    final v = d == front ? 1.4 : 0.5 + 0.35 * (0.5 + 0.5 * math.sin(t * 5 - d * 0.9));
    o[cellAt(x, y)] = v * fade;
  }
}

void spiral(double t, Float32List o, PatternContext ctx) {
  clear(o);
  final head = mod(t / _spiralStep, (_spiralPath.length + _spiralRest).toDouble()).floor();
  final rest = head - _spiralPath.length;
  fillCells(o, centerCells, rest >= 0 ? 0.2 + 1.2 * (1 - rest / _spiralRest) : 0.2);
  for (var k = 0; k < _spiralTail; k++) {
    final i = head - k;
    if (i < 0 || i >= _spiralPath.length) continue;
    final (x, y) = _spiralPath[i];
    light(o, x, y, k == 0 ? 1.4 : powInt(0.8, k) * 1.05);
  }
}
