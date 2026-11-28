import { test } from "node:test";
import assert from "node:assert/strict";
import { classifyTool, DotRenderer, PATTERNS, SCENE_COLORS, SCENE_DRIFT, sceneColor } from "dotmind";
import { present } from "../src/presentation.ts";
import { loadGolden } from "./fakes.ts";

const golden = loadGolden();

test("every golden pattern frame matches within tolerance", () => {
  assert.ok(golden.frames.length > 0);
  const out = new Float32Array(64);
  for (const { scene, t, progress, energy, values } of golden.frames) {
    out.fill(0);
    PATTERNS[scene](t, out, { energy, progress });
    for (let k = 0; k < 64; k++) {
      assert.ok(Math.abs(out[k] - values[k]) <= golden.tolerance, `${scene} t=${t} progress=${progress} dot ${k}`);
    }
  }
});

test("every golden tool name classifies to the reference kind", () => {
  assert.ok(golden.tools.length > 0);
  for (const { name, kind } of golden.tools) assert.equal(classifyTool(name), kind, name);
});

test("every golden scene key gets the reference scene and label in every look", () => {
  assert.ok(golden.looks.length > 0);
  for (const { activity, look, scene, label } of golden.looks) {
    const shown = present(activity, { look });
    assert.equal(shown.scene, scene, `${look} ${JSON.stringify(activity)}`);
    assert.equal(shown.text, label, `${look} ${JSON.stringify(activity)}`);
  }
});

test("every golden drifting colour matches the renderer colour at that scene time", () => {
  assert.ok(golden.colors.length > 0);
  for (const { scene, t, rgb } of golden.colors) {
    const got = sceneColor(SCENE_COLORS[scene], SCENE_DRIFT[scene], t);
    for (let k = 0; k < 3; k++) assert.ok(Math.abs(got[k] - rgb[k]) <= golden.tolerance, `${scene} t=${t} channel ${k}`);
  }
});

test("a palette override disables the colour drift", () => {
  const renderer = new DotRenderer("bug", [10, 20, 30]);
  for (let i = 0; i < 150; i++) renderer.step(1 / 60);
  assert.deepEqual(renderer.color(), [10, 20, 30]);
  const drifting = new DotRenderer("bug");
  for (let i = 0; i < 150; i++) drifting.step(1 / 60);
  assert.notDeepEqual(drifting.color(), SCENE_COLORS.bug);
});
