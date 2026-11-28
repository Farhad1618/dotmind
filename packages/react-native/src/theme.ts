import { bareInk } from "./layout.ts";

export interface DotMindTheme {
  background: string;
  edge: string;
  well: string;
  ink: string;
  peak: string;
  fontFamily: string;
  fontSize: number;
  shimmerSeconds: number;
  auraNear: number;
  auraFar: number;
}

export const DEFAULT_THEME: DotMindTheme = {
  background: "#0b0b0c",
  edge: "#26262a",
  well: "#050506",
  ink: "#8a8a92",
  peak: "#ffffff",
  fontFamily: "System",
  fontSize: 15,
  shimmerSeconds: 2.4,
  auraNear: 0.55,
  auraFar: 0.2,
};

export function resolveTheme(theme: Partial<DotMindTheme> | undefined): DotMindTheme {
  return theme ? { ...DEFAULT_THEME, ...theme } : DEFAULT_THEME;
}

export function bareTheme(theme: Partial<DotMindTheme> | undefined, scheme: "light" | "dark" | null | undefined): DotMindTheme {
  return { ...DEFAULT_THEME, well: "transparent", ...bareInk(scheme), ...theme };
}
