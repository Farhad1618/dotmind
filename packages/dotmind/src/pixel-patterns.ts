import { at, bitmap, hash, light, mod, type Cell } from "./grid.ts";
import type { Pattern, PixelScene, RGB } from "./types.ts";

const BUG_HEAD = bitmap([
  "........",
  "........",
  "..####..",
  ".######.",
]);
const BUG_ABDOMEN = bitmap([
  "........",
  "........",
  "........",
  "........",
  ".######.",
  ".######.",
  "..####..",
]);
const BUG_ANTENNAE: Cell[] = [[1, 0], [2, 1], [6, 0], [5, 1]];
const BUG_EYES: Cell[] = [[2, 3], [5, 3]];
const BUG_LEGS: readonly Cell[][] = [
  [[0, 3], [7, 3], [0, 5], [7, 5], [1, 7], [6, 7]],
  [[0, 4], [7, 4], [0, 6], [7, 6], [2, 7], [5, 7]],
];
const BUG_PERIOD = 6.3;
const BUG_FORM = 1.4;
const BUG_FADE = 5.2;
const BUG_SCAN_ROW = 0.2;
const BUG_GLITCH = 0.35;
const BUG_ROW = new Float32Array(8);

function sparkle(o: Float32Array, t: number, amount: number): void {
  const k = Math.floor(t / BUG_GLITCH);
  for (let i = 0; i < 64; i++) {
    if (hash(i, k) > 1 - 0.14 * amount) o[i] = Math.max(o[i], 0.35 + 0.6 * hash(i, k + 0.5));
  }
}

const LINE_WIDTHS = [8, 6, 7, 5];
const LINE_READ = 0.45;
const LINE_CYCLE = LINE_READ * LINE_WIDTHS.length + 0.6;

interface Piece {
  cells: Cell[];
  start: number;
  land: number;
  y: number;
}

const BLOCK_DROPS: ReadonlyArray<readonly [readonly string[], number]> = [
  [["##", "##"], 0],
  [["####"], 4],
  [["##", "##"], 2],
  [["####"], 4],
  [["#..", "###"], 0],
  [["..#", "###"], 3],
  [["##", "##"], 6],
  [["####"], 1],
  [["##", "##"], 0],
  [["#", "#", "#"], 2],
  [["###"], 3],
  [["##", "##"], 6],
  [["###"], 3],
  [[".#.", "###"], 3],
];

const BLOCK_PIECES: Piece[] = (() => {
  const board = new Uint8Array(64);
  const pieces: Piece[] = [];
  let clock = 0;
  for (const [rows, x] of BLOCK_DROPS) {
    const shape = bitmap(rows);
    const fits = (y: number) =>
      shape.every(([cx, cy]) => y + cy < 8 && (y + cy < 0 || !board[at(x + cx, y + cy)]));
    let y = -rows.length;
    while (fits(y + 1)) y++;
    if (y < 0) break;
    for (const [cx, cy] of shape) board[at(x + cx, y + cy)] = 1;
    const fall = y + rows.length;
    pieces.push({ cells: shape.map(([cx, cy]) => [x + cx, cy] as Cell), start: clock, land: clock + fall, y });
    clock += fall + 1;
  }
  return pieces;
})();
const BLOCK_STEP = 0.075;
const BLOCK_FILLED = BLOCK_PIECES[BLOCK_PIECES.length - 1].land + 1;
const BLOCK_FLASH = 4;
const BLOCK_CLEAR = 8;
const BLOCK_CYCLE = BLOCK_FILLED + BLOCK_FLASH + BLOCK_CLEAR;

const SCAN_ROW = 0.4;
const SCAN_PASS = SCAN_ROW * 8;

export const PIXEL_PATTERNS: Record<PixelScene, Pattern> = {
  bug(t, o) {
    o.fill(0);
    const u = mod(t, BUG_PERIOD);
    const presence = u < BUG_FORM ? u / BUG_FORM : u < BUG_FADE ? 1 : 1 - (u - BUG_FADE) / (BUG_PERIOD - BUG_FADE);
    sparkle(o, t, 1 - 0.7 * presence);
    const legs = BUG_LEGS[Math.floor(t / 0.3) % 2];
    const solid = presence * 1.15;
    const dim = 0.5 + 0.5 * presence;
    for (const [x, y] of BUG_HEAD) if (hash(at(x, y), 21) < solid) light(o, x, y, 0.95 * dim);
    for (const [x, y] of BUG_ABDOMEN) if (hash(at(x, y), 21) < solid) light(o, x, y, (x === 3 || x === 4 ? 0.6 : 0.85) * dim);
    for (const [x, y] of BUG_ANTENNAE) if (hash(at(x, y), 21) < solid) light(o, x, y, 0.8 * dim);
    for (const [x, y] of legs) if (hash(at(x, y), 21) < solid) light(o, x, y, 0.8 * dim);
    if (presence >= 1) {
      const blink = u > 3.9 && u < 4.08;
      for (const [x, y] of BUG_EYES) o[at(x, y)] = blink ? 0.95 : 1.5;
    }
    const row = Math.floor(mod(t, BUG_SCAN_ROW * 8) / BUG_SCAN_ROW);
    for (let x = 0; x < 8; x++) {
      const i = at(x, row);
      o[i] = o[i] > 0.3 ? Math.min(1.5, o[i] + 0.45) : 0.5;
      if (row > 0 && o[i - 8] < 0.22) o[i - 8] = 0.22;
    }
    const k = Math.floor(t / BUG_GLITCH);
    if (hash(k, 29) > 0.55) {
      const y = Math.floor(hash(k, 31) * 8);
      const shift = hash(k, 37) > 0.5 ? 1 : -1;
      for (let x = 0; x < 8; x++) BUG_ROW[x] = o[at(mod(x - shift, 8), y)];
      for (let x = 0; x < 8; x++) o[at(x, y)] = BUG_ROW[x];
    }
  },

  blocks(t, o) {
    o.fill(0);
    const step = mod(Math.floor(t / BLOCK_STEP), BLOCK_CYCLE);
    const flashing = step >= BLOCK_FILLED && step < BLOCK_FILLED + BLOCK_FLASH;
    const cleared = step - BLOCK_FILLED - BLOCK_FLASH;
    for (const piece of BLOCK_PIECES) {
      if (step < piece.start) break;
      const landed = step >= piece.land;
      const y = landed ? piece.y : piece.y - (piece.land - step);
      const fresh = landed && step - piece.land < 2;
      let v = !landed ? 1.1 : fresh ? 1.35 : 0.72;
      if (flashing) v = step % 2 ? 1.4 : 0.9;
      for (const [x, cy] of piece.cells) {
        if (cleared >= 0 && y + cy >= 8 - cleared) continue;
        light(o, x, y + cy, cleared >= 0 ? 0.72 * (1 - cleared / BLOCK_CLEAR) + 0.1 : v);
      }
    }
  },

  scan(t, o) {
    const pass = Math.floor(t / SCAN_PASS);
    const u = t - pass * SCAN_PASS;
    const row = Math.floor(u / SCAN_ROW);
    const cursor = Math.floor(((u - row * SCAN_ROW) / SCAN_ROW) * 9) - 1;
    const noise = Math.floor(t / 1.3);
    for (let i = 0; i < 64; i++) {
      const x = i % 8;
      const y = Math.floor(i / 8);
      const h = hash(i, noise + pass * 17);
      let v = h > 0.62 ? 0.06 + 0.22 * h : 0;
      if (y < row) v = hash(i, pass + 31) > 0.5 ? 0.42 + (y === row - 1 ? 0.22 : 0) : 0;
      if (y === row) v = x < cursor ? 0.98 : x === cursor ? 1.5 : v;
      o[i] = v;
    }
  },

  lines(t, o) {
    o.fill(0);
    const u = mod(t, LINE_CYCLE);
    const line = Math.floor(u / LINE_READ);
    LINE_WIDTHS.forEach((w, k) => {
      const y = k * 2;
      const cursor = k === line ? Math.floor(((u - line * LINE_READ) / LINE_READ) * (w + 1)) : -1;
      for (let x = 0; x < w; x++) {
        o[at(x, y)] = k < line ? 0.6 : k > line ? 0.22 : x < cursor ? 0.9 : x === cursor ? 1.5 : 0.22;
      }
    });
  },
};

export const PIXEL_COLORS: Record<PixelScene, RGB> = {
  bug: [72, 164, 255],
  blocks: [255, 150, 40],
  scan: [255, 82, 72],
  lines: [64, 112, 255],
};

export const PIXEL_DRIFT: Partial<Record<PixelScene, RGB>> = {
  bug: [70, 220, 130],
};
