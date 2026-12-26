import type { ConfigState, MutationResult } from "./types";

async function j<T>(r: Response): Promise<T> {
  return (await r.json()) as T;
}

export async function fetchConfig(path?: string): Promise<ConfigState> {
  const q = path ? `?path=${encodeURIComponent(path)}` : "";
  return j(await fetch(`/api/config${q}`));
}

export async function setOption(key: string, value: string, live: boolean, path?: string): Promise<MutationResult> {
  return j(await fetch("/api/set", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ key, value, live, path }),
  }));
}

export async function resetOption(key: string, live: boolean, path?: string): Promise<MutationResult> {
  return j(await fetch("/api/reset", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ key, live, path }),
  }));
}

export async function fetchStatus(): Promise<{ ok: boolean; mmsg: boolean; version: string }> {
  return j(await fetch("/api/status"));
}
