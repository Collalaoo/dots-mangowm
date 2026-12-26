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
  value: string;
  owner: string;
  differs: boolean;
}

export interface ConfigFile {
  path: string;
  exists: boolean;
}

export interface ConfigState {
  ok: boolean;
  root: string;
  writeTarget: string;
  files: ConfigFile[];
  categoryLabels: Record<string, string>;
  categoryOrder: string[];
  layouts: string[];
  options: Opt[];
  mangoVersion: string;
}

export interface MutationResult {
  ok: boolean;
  error?: string;
  key?: string;
  value?: string;
  owner?: string;
  applied?: boolean;
  applyMsg?: string;
  config?: ConfigState;
}
