// Mango colors are 0xRRGGBBAA. CSS needs #RRGGBBAA or rgba().
export function mangoToCss(input: string): string {
  const m = input.trim().match(/^(?:0x|#)([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/);
  if (!m) return "#888888";
  const hex = m[1];
  const r = parseInt(hex.slice(0, 2), 16);
  const g = parseInt(hex.slice(2, 4), 16);
  const b = parseInt(hex.slice(4, 6), 16);
  const a = hex.length === 8 ? parseInt(hex.slice(6, 8), 16) / 255 : 1;
  return `rgba(${r}, ${g}, ${b}, ${a.toFixed(3)})`;
}

export function mangoToHexColorInput(input: string): string {
  // HTML <input type=color> takes #RRGGBB only.
  const m = input.trim().match(/^(?:0x|#)([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/);
  if (!m) return "#888888";
  return "#" + m[1].slice(0, 6).toLowerCase();
}

export function hexColorInputToMango(hex: string, prev: string): string {
  // Preserve alpha from previous mango color when possible.
  const prevMatch = prev.trim().match(/^(?:0x|#)([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/);
  const alpha = prevMatch && prevMatch[1].length === 8 ? prevMatch[1].slice(6, 8) : "ff";
  const clean = hex.replace("#", "").slice(0, 6);
  const prefix = prev.trim().startsWith("#") ? "#" : "0x";
  return `${prefix}${clean}${alpha}`;
}

export function mangoAlpha(input: string): number {
  const m = input.trim().match(/^(?:0x|#)([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/);
  if (!m || m[1].length !== 8) return 1;
  return parseInt(m[1].slice(6, 8), 16) / 255;
}
