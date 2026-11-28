import { test } from "node:test";
import assert from "node:assert/strict";
import { buildFrames } from "./export.mjs";

test("exports 660 frames of 64 cells from the real renderer", () => {
  const { fps, grid, frames } = buildFrames();
  assert.equal(fps, 30);
  assert.equal(grid, 8);
  assert.equal(frames.length, 660);
  assert.ok(frames.every((f) => f.values.length === 64 && f.values.every((v) => v >= 0 && v <= 1.5)));
  assert.equal(frames[0].label, "Thinking");
  assert.equal(frames[160].label, "Searching");
  assert.equal(frames[600].label, "Done");
  assert.equal(frames[640].label, "Thinking");
  assert.notDeepEqual(frames[140].color, frames[200].color);
});

test("tours the three looks and carries each look's cell shape", () => {
  const { frames } = buildFrames();
  assert.deepEqual([frames[0], frames[420], frames[540]].map((f) => f.look), ["icons", "pixel", "classic"]);
  assert.deepEqual([frames[0], frames[420], frames[540]].map((f) => f.shape), ["dot", "squircle", "dot"]);
  assert.equal(frames[490].label, "Debugging");
  assert.equal(frames[659].look, "icons");
});

test("the last frame leads into the first so the film loops", () => {
  const { frames } = buildFrames();
  const gap = (a, b) => Math.max(...a.values.map((v, i) => Math.abs(v - b.values[i])));
  assert.deepEqual(frames[659].color, frames[0].color);
  assert.ok(gap(frames[659], frames[0]) <= gap(frames[0], frames[1]) * 3 + 0.05);
});
