<p align="center">
  <img src="docs/hero.webp" alt="The dotmind matrix following a Claude turn: thinking, searching, running code, reading files, writing, done" width="800">
</p>

<h1 align="center">dotmind</h1>

<p align="center">
  A status indicator that follows your model's stream.<br>
  It shows thinking, searching, running code and writing as they happen.
</p>

<p align="center">
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/logos/react-dark.svg"><img src="docs/logos/react-light.svg" alt="React" height="28"></picture>&nbsp;&nbsp;&nbsp;
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/logos/vue-dark.svg"><img src="docs/logos/vue-light.svg" alt="Vue" height="28"></picture>&nbsp;&nbsp;&nbsp;
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/logos/svelte-dark.svg"><img src="docs/logos/svelte-light.svg" alt="Svelte" height="28"></picture>&nbsp;&nbsp;&nbsp;
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/logos/html5-dark.svg"><img src="docs/logos/html5-light.svg" alt="HTML" height="28"></picture>&nbsp;&nbsp;&nbsp;
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/logos/swift-dark.svg"><img src="docs/logos/swift-light.svg" alt="Swift" height="28"></picture>&nbsp;&nbsp;&nbsp;
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/logos/android-dark.svg"><img src="docs/logos/android-light.svg" alt="Android" height="28"></picture>&nbsp;&nbsp;&nbsp;
  <picture><source media="(prefers-color-scheme: dark)" srcset="docs/logos/flutter-dark.svg"><img src="docs/logos/flutter-light.svg" alt="Flutter" height="28"></picture>&nbsp;&nbsp;&nbsp;
  <br>
  <sub>React · Vue · Svelte · HTML · iOS and macOS · Android · Flutter · React Native</sub>
</p>

<p align="center">
  <a href="https://www.npmjs.com/package/dotmind"><img alt="npm dotmind" src="https://img.shields.io/npm/v/dotmind?label=dotmind&color=8f7dff"></a>
  <a href="https://github.com/Farhad1618/dotmind/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/Farhad1618/dotmind/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-blue"></a>
</p>

## Install

| Platform | Install |
|---|---|
| Web: React, Vue, Svelte, plain HTML | `npm install dotmind` |
| React Native | `npm install dotmind-native` |
| iOS, macOS, watchOS, tvOS, visionOS | Swift Package Manager: `https://github.com/Farhad1618/dotmind`, from `0.3.0` |
| Flutter | `dotmind: { git: { url: https://github.com/Farhad1618/dotmind, path: packages/flutter } }` until it lands on pub.dev |
| Android (Compose) | Maven Central release coming. Until then, include `packages/android` as a module, see its [README](packages/android/README.md) |

The web package has no runtime dependencies. React is an optional peer.

## Use

```tsx
import { DotMind, useActivityTracker } from "dotmind/react";
import { followAnthropicStream } from "dotmind/anthropic";

function Reply() {
  const tracker = useActivityTracker();

  async function ask() {
    const stream = client.messages.stream({ model, max_tokens, messages, tools });
    followAnthropicStream(stream, tracker);
  }

  return <DotMind tracker={tracker} />;
}
```

With the Vercel AI SDK there is nothing to wire up; derive the activity from `useChat`:

```tsx
import { DotMind } from "dotmind/react";
import { aiSdkActivity } from "dotmind/ai-sdk";

const { messages, status } = useChat();
<DotMind activity={aiSdkActivity(messages, status)} />;
```

The web component, the OpenAI adapter and driving it by hand are in the [web package README](packages/dotmind/README.md).

## States

<p align="center">
  <img src="docs/states.gif" alt="Twelve dotmind states, each with its own dot pattern" width="800">
</p>

The picture comes from the tool's name. `web_search` gets a radar, `bash` gets a cursor, `run_sql` gets stacked disks.

## Looks

<p align="center">
  <img src="docs/looks.gif" alt="The icons look with a coloured glow and the pixel look on squircle cells" width="800">
</p>

Three looks ship: `classic`, `icons` and `pixel`. Set one with `look`.

Cells come in three shapes: `dot`, `square` and `squircle`, the continuous corner Apple uses on app icons. Each look picks one, and `shape` overrides it.

## Reference

- [Options, adapters and every state](packages/dotmind/README.md)
- [Swift](packages/swift/README.md) · [Android](packages/android/README.md) · [Flutter](packages/flutter/README.md) · [React Native](packages/react-native/README.md)
- [Rendering spec](spec/SPEC.md), which all five ports are tested against

## Credits

The eight fixed scenes and the optional `pill` variant are recreated from a design by [@guanmo_ai](https://x.com/guanmo_ai/status/2125789137353478251).

## License

MIT
