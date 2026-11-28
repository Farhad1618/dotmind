import { mkdir, writeFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { DotRenderer, LOOKS, classifyTool, labelFor, sceneFor } from "../../packages/dotmind/dist/index.js";
import { DURATION, FPS, TIMELINE } from "./timeline.mjs";

const round = (v) => Math.round(v * 10000) / 10000;

function resolve(activity) {
  return activity.phase === "tool" ? { ...activity, kind: activity.kind ?? classifyTool(activity.tool) } : activity;
}

export function buildFrames() {
  const steps = TIMELINE.map((step) => ({ ...step, activity: resolve(step.activity) }));
  const renderer = new DotRenderer(sceneFor(steps[0].activity, steps[0].look));
  const frames = [];
  const dt = 1 / FPS;
  const total = FPS * DURATION;
  let index = 0;
  let chars = 0;
  for (let i = 0; i < total * 2; i++) {
    const time = (i % total) * dt;
    let next = 0;
    while (next + 1 < steps.length && time >= steps[next + 1].at) next += 1;
    if (next !== index) {
      index = next;
      chars = 0;
      renderer.show(sceneFor(steps[index].activity, steps[index].look));
      renderer.feed(steps[index].feed ? chars : undefined);
    }
    const step = steps[index];
    if (step.feed) renderer.feed((chars += step.feed * dt));
    renderer.step(dt);
    if (i < total) continue;
    frames.push({
      label: labelFor(step.activity),
      look: step.look,
      shape: LOOKS[step.look].shape,
      color: renderer.color().map((v) => Math.round(v)),
      values: [...renderer.sample()].map((v) => round(Math.min(1.5, Math.max(0, v)))),
    });
  }
  return { fps: FPS, grid: 8, frames };
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const out = fileURLToPath(new URL("./out/frames.json", import.meta.url));
  await mkdir(fileURLToPath(new URL("./out/", import.meta.url)), { recursive: true });
  const data = buildFrames();
  await writeFile(out, JSON.stringify(data));
  console.log(`${out}: ${data.frames.length} frames`);
}
