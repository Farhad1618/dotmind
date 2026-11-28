import { test } from "node:test";
import assert from "node:assert/strict";
import { DEFAULT_VARIANT, DOTMIND_CSS, variantFromAttribute } from "../src/mount.ts";

test("bare is the default variant", () => assert.equal(DEFAULT_VARIANT, "bare"));

test("bare has no well and takes the host text colour", () => {
  assert.match(DOTMIND_CSS, /\.dm--bare \.dm-well\{background:transparent\}/);
  assert.match(DOTMIND_CSS, /\.dm--bare\{--dm-ink-d:color-mix\(in srgb,currentColor 60%,transparent\);--dm-peak-d:currentColor\}/);
});

test("a caller's --dm-ink still wins", () => assert.match(DOTMIND_CSS, /var\(--dm-ink,var\(--dm-ink-d\)\)/));

test("the pill keeps its colours", () => {
  assert.match(DOTMIND_CSS, /\.dm--pill\{[^}]*background:var\(--dm-bg,#0b0b0c\)/);
  assert.match(DOTMIND_CSS, /--dm-ink-d:#8a8a92;--dm-peak-d:#fff/);
});

test("variantFromAttribute falls back to bare", () => {
  assert.equal(variantFromAttribute("pill"), "pill");
  assert.equal(variantFromAttribute(null), "bare");
  assert.equal(variantFromAttribute("tile"), "bare");
});

test("the label keeps its inherited colour so currentColor resolves to the host's", () => {
  assert.doesNotMatch(DOTMIND_CSS, /\.dm-label\{[^}]*[;{]color:transparent/);
  assert.match(DOTMIND_CSS, /-webkit-text-fill-color:transparent/);
});

test("in bare the shimmer's glow stop is the peak, not the pale scene glow", () => {
  assert.match(DOTMIND_CSS, /\.dm--bare \.dm-label\{--dm-glow:var\(--dm-peak,var\(--dm-peak-d\)\)\}/);
});
