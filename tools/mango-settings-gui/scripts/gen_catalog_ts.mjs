#!/usr/bin/env node
// Generate src/lib/catalog.ts from mangowm.github.io config schema.
// Usage: node scripts/gen_catalog_ts.mjs <schema/data dir> [out]
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { join } from "node:path";
import { tmpdir } from "node:os";

const dataDir = process.argv[2];
if (!dataDir) { console.error("usage: node scripts/gen_catalog_ts.mjs <schema/data dir> [out]"); process.exit(2); }
const outPath = process.argv[3] ?? join("src", "lib", "catalog.ts");

const stage = mkdtempSync(join(tmpdir(), "mango-catalog-"));
for (const name of ["globals.ts", "globalMeta.ts", "categories.ts", "layouts.ts", "tags.ts"]) {
  const src = readFileSync(join(dataDir, name), "utf8")
    .replace(/from "(\.[^"]+?)"/g, (m, p) => (p.endsWith(".ts") ? m : `from "${p}.ts"`));
  writeFileSync(join(stage, name), src);
}
{
  const src = readFileSync(join(dataDir, "..", "version.ts"), "utf8");
  writeFileSync(join(stage, "version.ts"), src);
}
const { GLOBALS } = await import(join(stage, "globals.ts"));
const { GLOBAL_META } = await import(join(stage, "globalMeta.ts"));
const { CATEGORIES, GLOBAL_CATEGORY_ORDER } = await import(join(stage, "categories.ts"));
const { LAYOUTS } = await import(join(stage, "layouts.ts"));
const { MANGO_VERSION } = await import(join(stage, "version.ts"));

const EXTRA_GLOBALS = [
  { key: "animation_duration_overview", type: "int", default: 300, min: 0, max: 50000,
    label: "Overview Animation Duration",
    description: "Overview enter and exit animation duration (ms). mango >= 0.19 only.",
    category: "animation", aliases: ["overview duration", "overview ms"] },
  { key: "cursor_open_warp", type: "bool", default: false,
    label: "Cursor Open Warp",
    description: "Warp cursor when opening a window. mango >= 0.19 only.",
    category: "behaviour", aliases: ["warp on open"] },
  { key: "workspace_overview_border_width", type: "int", default: 2, min: 0, max: 100,
    label: "Workspace Overview Border Width",
    description: "Border width in the workspace overview grid. mango >= 0.19 only.",
    category: "layout", aliases: ["overview border"] },
  { key: "workspace_overview_gap", type: "int", default: 5, min: 0, max: 1000,
    label: "Workspace Overview Gap",
    description: "Gap between windows in the workspace overview grid. mango >= 0.19 only.",
    category: "layout", aliases: ["overview grid gap"] },
  { key: "workspace_overview_occupied_keep_seen_tags", type: "bool", default: true,
    label: "Workspace Overview Keep Seen Tags",
    description: "Keep already-seen (occupied) tags visible in the workspace overview. mango >= 0.19 only.",
    category: "layout", aliases: ["overview occupied tags"] },
  { key: "workspace_overview_scroll_direction", type: "enum", default: "vertical",
    options: [{ value: "vertical" }, { value: "horizontal" }],
    label: "Workspace Overview Scroll Direction",
    description: "Scrolling direction in the workspace overview. mango >= 0.19 only.",
    category: "layout", aliases: ["overview scroll"] },
];
const EXTRA_META = Object.fromEntries(EXTRA_GLOBALS.map((o) => [o.key, { category: o.category, aliases: o.aliases }]));
const ALL_GLOBALS = [...GLOBALS, ...EXTRA_GLOBALS.filter((e) => !GLOBALS.some((g) => g.key === e.key))];

const toText = (v) => {
  if (typeof v === "boolean") return v ? "1" : "0";
  if (Array.isArray(v)) return v.join(",");
  return String(v);
};

const kindMap = {
  bool: "bool", int: "int", float: "float", string: "string",
  enum: "enum", color: "color", curve: "curve", preset: "preset",
  "layout-array": "layout-array",
};

const opts = [];
for (const opt of ALL_GLOBALS) {
  const kind = kindMap[opt.type];
  if (!kind) continue;
  const meta = GLOBAL_META[opt.key] ?? EXTRA_META[opt.key] ?? {};
  const category = meta.category ?? "system";
  const aliases = (meta.aliases ?? []).join(", ");
  const options = opt.type === "enum" ? (opt.options ?? []).map((o) => String(o.value)) : undefined;
  const item = {
    key: opt.key,
    kind,
    default: toText(opt.default),
    label: opt.label ?? "",
    description: opt.description ?? "",
    category,
    aliases,
  };
  if (opt.min !== undefined) item.min = opt.min;
  if (opt.max !== undefined) item.max = opt.max;
  if (options) item.options = options;
  opts.push(item);
}

const out = `// @generated from mangowm.github.io packages/config schema (mango ${MANGO_VERSION})
// Regenerate: node scripts/gen_catalog_ts.mjs <path-to-schema/data>

export type Kind = "bool" | "int" | "float" | "string" | "enum" | "color" | "curve" | "preset" | "layout-array";

export interface Opt {
  key: string;
  kind: Kind;
  default: string;
  label: string;
  description: string;
  category: string;
  min?: number;
  max?: number;
  options?: string[];
  aliases: string;
}

export const MANGO_VERSION = ${JSON.stringify(MANGO_VERSION)};

export const CATEGORY_LABELS: Record<string, string> = ${JSON.stringify(Object.fromEntries(Object.entries(CATEGORIES).map(([id,v]) => [id, v.label])), null, 2)};

export const CATEGORY_ORDER: string[] = ${JSON.stringify(GLOBAL_CATEGORY_ORDER, null, 2)};

export const LAYOUTS: string[] = ${JSON.stringify(LAYOUTS, null, 2)};

export const OPTIONS: Opt[] = ${JSON.stringify(opts, null, 2)};
`;
writeFileSync(outPath, out);
console.log(`wrote ${outPath}: ${opts.length} options`);
