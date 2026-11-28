export const FPS = 30;
export const DURATION = 22;

export const TIMELINE = [
  { at: 0, look: "icons", activity: { phase: "thinking" } },
  { at: 5.0, look: "icons", activity: { phase: "tool", tool: "web_search" } },
  { at: 6.3, look: "icons", activity: { phase: "tool", tool: "bash" } },
  { at: 7.6, look: "icons", activity: { phase: "tool", tool: "read_file" } },
  { at: 8.9, look: "icons", activity: { phase: "tool", tool: "run_sql" } },
  { at: 10.2, look: "icons", activity: { phase: "writing" }, feed: 180 },
  { at: 11.9, look: "icons", activity: { phase: "done" } },
  { at: 13.2, look: "pixel", activity: { phase: "tool", tool: "web_search" } },
  { at: 14.5, look: "pixel", activity: { phase: "tool", tool: "bash" } },
  { at: 15.8, look: "pixel", activity: { phase: "tool", kind: "debug", tool: "debugger" } },
  { at: 17.1, look: "classic", activity: { phase: "thinking" } },
  { at: 18.2, look: "classic", activity: { phase: "tool", tool: "web_search" } },
  { at: 19.3, look: "classic", activity: { phase: "done" } },
  { at: 20.6, look: "icons", activity: { phase: "thinking" } },
];
