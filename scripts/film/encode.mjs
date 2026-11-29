import { mkdtemp, readdir, rm, stat } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { execFile } from "node:child_process";
import { promisify } from "node:util";

const run = promisify(execFile);
const [dir, name, gifFps = "20", gifWidth = "800"] = process.argv.slice(2);
if (!dir || !name) {
  console.error("usage: node scripts/film/encode.mjs <png dir> <name> [gif fps] [gif width]");
  process.exit(1);
}

const docs = fileURLToPath(new URL("../../docs/", import.meta.url));
const input = ["-framerate", "30", "-pattern_type", "glob", "-i", join(dir, "*.png")];
const glow = "format=gbrp,split[sharp][soft];[soft]colorlevels=rimin=0.1:gimin=0.1:bimin=0.1,gblur=sigma=22[halo];[sharp][halo]blend=all_mode=screen:all_opacity=0.4";
const mp4 = join(docs, `${name}.mp4`);
const gif = join(docs, `${name}.gif`);
const webp = join(docs, `${name}.webp`);

async function encodeWebp() {
  const work = await mkdtemp(join(tmpdir(), "dotmind-webp-"));
  try {
    await run("ffmpeg", ["-y", "-loglevel", "error", ...input, "-vf", `${glow},format=rgb24`, join(work, "%04d.png")]);
    const frames = (await readdir(work)).filter((file) => file.endsWith(".png")).sort();
    let next = 0;
    const worker = async () => {
      while (next < frames.length) {
        const png = join(work, frames[next++]);
        await run("cwebp", ["-quiet", "-q", "75", "-m", "6", "-sharp_yuv", png, "-o", png.replace(/\.png$/, ".webp")]);
      }
    };
    await Promise.all(Array.from({ length: 8 }, worker));
    const args = frames.flatMap((file, i) => ["-frame", join(work, file.replace(/\.png$/, ".webp")), `+${i % 3 === 2 ? 34 : 33}+0+0+0-b`]);
    await run("webpmux", [...args, "-loop", "0", "-bgcolor", "255,0,0,0", "-o", webp], { maxBuffer: 1 << 26 });
  } finally {
    await rm(work, { recursive: true, force: true });
  }
}

await run("ffmpeg", ["-y", "-loglevel", "error", ...input, "-vf", `${glow},format=yuv420p`, "-c:v", "libx264", "-crf", "18", "-movflags", "+faststart", mp4]);
await run("ffmpeg", [
  "-y", "-loglevel", "error", "-i", mp4,
  "-vf", `fps=${gifFps},scale=${gifWidth}:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4`,
  "-loop", "0", gif,
]);
await encodeWebp();
for (const file of [mp4, gif, webp]) console.log(`${file} ${((await stat(file)).size / 1024 / 1024).toFixed(2)} MB`);
