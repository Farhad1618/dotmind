import 'dart:math' as math;
import 'dart:typed_data';

import 'grid.dart';
import 'pattern.dart';

final List<Cell> _bugHead = bitmap(const ['........', '........', '..####..', '.######.']);
final List<Cell> _bugAbdomen = bitmap(const [
  '........',
  '........',
  '........',
  '........',
  '.######.',
  '.######.',
  '..####..',
]);
const List<Cell> _bugAntennae = [(1, 0), (2, 1), (6, 0), (5, 1)];
const List<Cell> _bugEyes = [(2, 3), (5, 3)];
const List<List<Cell>> _bugLegs = [
  [(0, 3), (7, 3), (0, 5), (7, 5), (1, 7), (6, 7)],
  [(0, 4), (7, 4), (0, 6), (7, 6), (2, 7), (5, 7)],
];
const double _bugPeriod = 6.3;
const double _bugForm = 1.4;
const double _bugFade = 5.2;
const double _bugScanRow = 0.2;
const double _bugGlitch = 0.35;
final Float32List _bugRow = Float32List(8);

void _sparkle(Float32List o, double t, double amount) {
  final k = (t / _bugGlitch).floor();
  for (var i = 0; i < cellCount; i++) {
    if (hash(i, k) > 1 - 0.14 * amount) o[i] = math.max(o[i], 0.35 + 0.6 * hash(i, k + 0.5));
  }
}

const List<int> _lineWidths = [8, 6, 7, 5];
const double _lineRead = 0.45;
final double _lineCycle = _lineRead * _lineWidths.length + 0.6;

typedef _Piece = ({List<Cell> cells, int start, int land, int y});

const List<(List<String>, int)> _blockDrops = [
  (['##', '##'], 0),
  (['####'], 4),
  (['##', '##'], 2),
  (['####'], 4),
  (['#..', '###'], 0),
  (['..#', '###'], 3),
  (['##', '##'], 6),
  (['####'], 1),
  (['##', '##'], 0),
  (['#', '#', '#'], 2),
  (['###'], 3),
  (['##', '##'], 6),
  (['###'], 3),
  (['.#.', '###'], 3),
];

final List<_Piece> _blockPieces = () {
  final board = Uint8List(cellCount);
  final pieces = <_Piece>[];
  var clock = 0;
  for (final (rows, x) in _blockDrops) {
    final shape = bitmap(rows);
    bool fits(int y) =>
        shape.every((c) => y + c.$2 < gridSize && (y + c.$2 < 0 || board[cellAt(x + c.$1, y + c.$2)] == 0));
    var y = -rows.length;
    while (fits(y + 1)) {
      y++;
    }
    if (y < 0) break;
    for (final (cx, cy) in shape) {
      board[cellAt(x + cx, y + cy)] = 1;
    }
    final fall = y + rows.length;
    pieces.add((
      cells: List<Cell>.unmodifiable([for (final (cx, cy) in shape) (x + cx, cy)]),
      start: clock,
      land: clock + fall,
      y: y,
    ));
    clock += fall + 1;
  }
  return List<_Piece>.unmodifiable(pieces);
}();
const double _blockStep = 0.075;
final int _blockFilled = _blockPieces.last.land + 1;
const int _blockFlash = 4;
const int _blockClear = 8;
final int _blockCycle = _blockFilled + _blockFlash + _blockClear;

const double _scanRow = 0.4;
const double _scanPass = _scanRow * 8;

void bug(double t, Float32List o, PatternContext ctx) {
  clear(o);
  final u = mod(t, _bugPeriod);
  final presence = u < _bugForm
      ? u / _bugForm
      : u < _bugFade
      ? 1.0
      : 1 - (u - _bugFade) / (_bugPeriod - _bugFade);
  _sparkle(o, t, 1 - 0.7 * presence);
  final legs = _bugLegs[(t / 0.3).floor() % 2];
  final solid = presence * 1.15;
  final dim = 0.5 + 0.5 * presence;
  for (final (x, y) in _bugHead) {
    if (hash(cellAt(x, y), 21) < solid) light(o, x, y, 0.95 * dim);
  }
  for (final (x, y) in _bugAbdomen) {
    if (hash(cellAt(x, y), 21) < solid) light(o, x, y, (x == 3 || x == 4 ? 0.6 : 0.85) * dim);
  }
  for (final (x, y) in _bugAntennae) {
    if (hash(cellAt(x, y), 21) < solid) light(o, x, y, 0.8 * dim);
  }
  for (final (x, y) in legs) {
    if (hash(cellAt(x, y), 21) < solid) light(o, x, y, 0.8 * dim);
  }
  if (presence >= 1) {
    final blink = u > 3.9 && u < 4.08;
    for (final (x, y) in _bugEyes) {
      o[cellAt(x, y)] = blink ? 0.95 : 1.5;
    }
  }
  final row = (mod(t, _bugScanRow * 8) / _bugScanRow).floor();
  for (var x = 0; x < gridSize; x++) {
    final i = cellAt(x, row);
    o[i] = o[i] > 0.3 ? math.min(1.5, o[i] + 0.45) : 0.5;
    if (row > 0 && o[i - 8] < 0.22) o[i - 8] = 0.22;
  }
  final k = (t / _bugGlitch).floor();
  if (hash(k, 29) > 0.55) {
    final y = (hash(k, 31) * 8).floor();
    final shift = hash(k, 37) > 0.5 ? 1 : -1;
    for (var x = 0; x < gridSize; x++) {
      _bugRow[x] = o[cellAt(modInt(x - shift, 8), y)];
    }
    for (var x = 0; x < gridSize; x++) {
      o[cellAt(x, y)] = _bugRow[x];
    }
  }
}

void blocks(double t, Float32List o, PatternContext ctx) {
  clear(o);
  final step = (t / _blockStep).floor() % _blockCycle;
  final flashing = step >= _blockFilled && step < _blockFilled + _blockFlash;
  final cleared = step - _blockFilled - _blockFlash;
  for (final piece in _blockPieces) {
    if (step < piece.start) break;
    final landed = step >= piece.land;
    final y = landed ? piece.y : piece.y - (piece.land - step);
    final fresh = landed && step - piece.land < 2;
    var v = !landed
        ? 1.1
        : fresh
        ? 1.35
        : 0.72;
    if (flashing) v = step.isOdd ? 1.4 : 0.9;
    for (final (x, cy) in piece.cells) {
      if (cleared >= 0 && y + cy >= gridSize - cleared) continue;
      light(o, x, y + cy, cleared >= 0 ? 0.72 * (1 - cleared / _blockClear) + 0.1 : v);
    }
  }
}

void scan(double t, Float32List o, PatternContext ctx) {
  final pass = (t / _scanPass).floor();
  final u = t - pass * _scanPass;
  final row = (u / _scanRow).floor();
  final cursor = ((u - row * _scanRow) / _scanRow * 9).floor() - 1;
  final noise = (t / 1.3).floor();
  for (var i = 0; i < cellCount; i++) {
    final x = cellX(i);
    final y = cellY(i);
    final h = hash(i, noise + pass * 17);
    var v = h > 0.62 ? 0.06 + 0.22 * h : 0.0;
    if (y < row) v = hash(i, pass + 31) > 0.5 ? 0.42 + (y == row - 1 ? 0.22 : 0) : 0;
    if (y == row) {
      v = x < cursor
          ? 0.98
          : x == cursor
          ? 1.5
          : v;
    }
    o[i] = v;
  }
}

void lines(double t, Float32List o, PatternContext ctx) {
  clear(o);
  final u = mod(t, _lineCycle);
  final line = (u / _lineRead).floor();
  for (var k = 0; k < _lineWidths.length; k++) {
    final w = _lineWidths[k];
    final y = k * 2;
    final cursor = k == line ? ((u - line * _lineRead) / _lineRead * (w + 1)).floor() : -1;
    for (var x = 0; x < w; x++) {
      o[cellAt(x, y)] = k < line
          ? 0.6
          : k > line
          ? 0.22
          : x < cursor
          ? 0.9
          : x == cursor
          ? 1.5
          : 0.22;
    }
  }
}
