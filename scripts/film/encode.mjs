import { stat } from "node:fs/promises";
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

await run("ffmpeg", ["-y", "-loglevel", "error", ...input, "-vf", `${glow},format=yuv420p`, "-c:v", "libx264", "-crf", "18", "-movflags", "+faststart", mp4]);
await run("ffmpeg", [
  "-y", "-loglevel", "error", "-i", mp4,
  "-vf", `fps=${gifFps},scale=${gifWidth}:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4`,
  "-loop", "0", gif,
]);
for (const file of [mp4, gif]) console.log(`${file} ${((await stat(file)).size / 1024 / 1024).toFixed(2)} MB`);
