import { test } from "node:test";
import assert from "node:assert/strict";
import { DEFAULT_VARIANT, bareInk, shimmerGlow } from "../src/layout.ts";
import { DEFAULT_THEME, bareTheme, resolveTheme } from "../src/theme.ts";

test("bare is the default variant", () => assert.equal(DEFAULT_VARIANT, "bare"));

test("bare ink follows the colour scheme", () => {
  assert.deepEqual(bareInk("dark"), { ink: "rgba(255,255,255,0.6)", peak: "#ffffff" });
  assert.deepEqual(bareInk("light"), { ink: "rgba(0,0,0,0.6)", peak: "#000000" });
  assert.deepEqual(bareInk(null), bareInk("light"));
  assert.deepEqual(bareInk(undefined), bareInk("light"));
});

test("the bare theme has no well and takes the scheme's text colour", () => {
  const theme = bareTheme(undefined, "dark");
  assert.equal(theme.well, "transparent");
  assert.equal(theme.ink, "rgba(255,255,255,0.6)");
  assert.equal(theme.peak, "#ffffff");
  assert.equal(theme.fontSize, DEFAULT_THEME.fontSize);
});

test("a caller's colours win in bare", () => {
  const theme = bareTheme({ ink: "#aa0000", well: "#0000aa" }, "light");
  assert.equal(theme.ink, "#aa0000");
  assert.equal(theme.well, "#0000aa");
  assert.equal(theme.peak, "#000000");
});

test("the pill theme is untouched", () => assert.equal(resolveTheme(undefined), DEFAULT_THEME));

test("the bare shimmer glow is the peak", () => {
  assert.equal(shimmerGlow("bare", "#000000", [150, 104, 255]), "#000000");
  assert.equal(shimmerGlow("pill", "#ffffff", [150, 104, 255]), "rgb(150,104,255)");
});
