import { useEffect, useMemo, useRef, useState } from "react";
import { fetchConfig, fetchStatus, resetOption, setOption } from "./lib/api";
import { hexColorInputToMango, mangoToHexColorInput } from "./lib/color";
import type { ConfigState, Opt } from "./lib/types";
import { AnimationPreview, BlurPreview, GapsPreview } from "./components/Previews";

type Section = { id: string; label: string; match: (o: Opt) => boolean };

const SECTIONS: Section[] = [
  { id: "appearance", label: "Appearance", match: (o) => o.category === "appearance" },
  { id: "gaps", label: "Gaps & Borders", match: (o) => /gap|border|radius|gapp/.test(o.key) },
  { id: "effects", label: "Window Effects", match: (o) => /^(blur|shadow|opacity|dim|focused_opacity|unfocused_opacity)/.test(o.key) || o.category === "window" && /blur|shadow|opacity|dim/.test(o.key) },
  { id: "animations", label: "Animations", match: (o) => o.category === "animation" },
  { id: "layout", label: "Layout", match: (o) => o.category === "layout" },
  { id: "behaviour", label: "Behaviour", match: (o) => ["behaviour", "focus"].includes(o.category) },
  { id: "input", label: "Input", match: (o) => o.category === "input" },
  { id: "rules", label: "Rules", match: (o) => ["rules", "window", "floating", "scratchpad", "tag", "monitor"].includes(o.category) },
  { id: "system", label: "System", match: (o) => ["system", "autostart", "environment", "security"].includes(o.category) },
  { id: "all", label: "All options", match: () => true },
];

function byKey(opts: Opt[]): Record<string, Opt> {
  const r: Record<string, Opt> = {};
  for (const o of opts) r[o.key] = o;
  return r;
}

export default function App() {
  const [config, setConfig] = useState<ConfigState | null>(null);
  const [err, setErr] = useState<string | null>(null);
  const [busyKey, setBusyKey] = useState<string | null>(null);
  const [notice, setNotice] = useState<string>("");
  const [section, setSection] = useState("appearance");
  const [query, setQuery] = useState("");
  const [live, setLive] = useState(true);
  const [mmsg, setMmsg] = useState<boolean | null>(null);
  const [playNonce, setPlayNonce] = useState(0);
  const [diffOnly, setDiffOnly] = useState(false);
  const timers = useRef<Record<string, number>>({});
  const local = useRef<Record<string, string>>({});
  const latestReq = useRef<Record<string, number>>({});
  const [, force] = useState(0);

  async function load() {
    try {
      setErr(null);
      const [c, s] = await Promise.all([fetchConfig(), fetchStatus().catch(() => ({ ok: false, mmsg: false, version: "" }))]);
      setConfig(c);
      setMmsg(s.mmsg);
      setNotice(`Loaded ${c.options.length} options from ${c.root}`);
    } catch (e: any) {
      setErr(String(e?.message ?? e));
    }
  }

  useEffect(() => { load(); }, []);

  const options = config?.options ?? [];
  const optsByKey = useMemo(() => byKey(options), [options]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    const sec = SECTIONS.find((s) => s.id === section) ?? SECTIONS[SECTIONS.length - 1];
    return options.filter((o) => {
      if (!sec.match(o)) return false;
      if (diffOnly && !o.differs && local.current[o.key] === undefined) return false;
      if (!q) return true;
      return o.key.toLowerCase().includes(q)
        || o.label.toLowerCase().includes(q)
        || o.description.toLowerCase().includes(q)
        || (o.aliases || "").toLowerCase().includes(q)
        || o.category.toLowerCase().includes(q);
    });
  }, [options, section, query, diffOnly]);

  function currentValue(o: Opt): string {
    return local.current[o.key] ?? o.value;
  }

  function bumpReq(key: string): number {
    const id = (latestReq.current[key] ?? 0) + 1;
    latestReq.current[key] = id;
    return id;
  }

  function isLatest(key: string, id: number): boolean {
    return latestReq.current[key] === id;
  }

  async function commit(key: string, value: string) {
    const reqId = bumpReq(key);
    setBusyKey(key);
    try {
      const res = await setOption(key, value, live);
      if (!isLatest(key, reqId)) return; // stale response
      if (!res.ok) {
        setNotice(`Error: ${res.error}`);
      } else {
        delete local.current[key];
        if (res.config) setConfig(res.config);
        const applied = res.applyMsg ? ` · ${res.applyMsg}` : "";
        setNotice(`${key} = ${res.value} · saved to ${res.owner}${applied}`);
        if (/animation|zoom|fade/.test(key)) setPlayNonce((n) => n + 1);
      }
    } catch (e: any) {
      if (!isLatest(key, reqId)) return;
      setNotice(`Error: ${String(e?.message ?? e)}`);
    } finally {
      if (isLatest(key, reqId)) {
        setBusyKey(null);
        force((n) => n + 1);
      }
    }
  }

  function scheduleCommit(key: string, value: string, ms: number) {
    window.clearTimeout(timers.current[key]);
    timers.current[key] = window.setTimeout(() => {
      delete timers.current[key];
      void commit(key, value);
    }, ms);
  }

  function onImmediateChange(o: Opt, value: string) {
    local.current[o.key] = value;
    force((n) => n + 1);
    window.clearTimeout(timers.current[o.key]);
    delete timers.current[o.key];
    void commit(o.key, value);
  }

  function onSliderChange(o: Opt, value: string) {
    local.current[o.key] = value;
    force((n) => n + 1);
    scheduleCommit(o.key, value, 120);
  }

  async function onReset(o: Opt) {
    window.clearTimeout(timers.current[o.key]);
    delete timers.current[o.key];
    delete local.current[o.key];
    const reqId = bumpReq(o.key);
    setBusyKey(o.key);
    try {
      const res = await resetOption(o.key, live);
      if (!isLatest(o.key, reqId)) return;
      if (!res.ok) setNotice(`Error: ${res.error}`);
      else {
        delete local.current[o.key];
        if (res.config) setConfig(res.config);
        setNotice(`${o.key} reset to default (${o.default}) · ${res.applyMsg ?? ""}`);
        if (/animation|zoom|fade/.test(o.key)) setPlayNonce((n) => n + 1);
      }
    } catch (e: any) {
      if (!isLatest(o.key, reqId)) return;
      setNotice(`Error: ${String(e?.message ?? e)}`);
    } finally {
      if (isLatest(o.key, reqId)) {
        setBusyKey(null);
        force((n) => n + 1);
      }
    }
  }

  const diffCount = options.filter((o) => o.differs).length;

  return (
    <div className="app">
      <aside className="sidebar">
        <div className="brand">
          <div className="brand-mark">m</div>
          <div>
            <div className="brand-title">MangoWC</div>
            <div className="brand-sub">Settings</div>
          </div>
        </div>

        <div className="sidebar-section">
          <div className="sidebar-label">Sections</div>
          {SECTIONS.map((s) => {
            const count = options.filter((o) => s.match(o)).length;
            return (
              <button key={s.id} className={`nav-item ${section === s.id ? "active" : ""}`} onClick={() => setSection(s.id)}>
                <span>{s.label}</span>
                <span className="nav-count">{count}</span>
              </button>
            );
          })}
        </div>

        <div className="sidebar-foot">
          <div className="meta-line">Schema {config?.mangoVersion ?? "..."}</div>
          <div className="meta-line">{options.length} options</div>
          <div className="meta-line">{diffCount} changed</div>
          <div className="meta-line" title={config?.writeTarget ?? ""}>Write: {shortPath(config?.writeTarget ?? "")}</div>
          <div className="meta-line">mmsg: {mmsg === null ? "…" : mmsg ? "found" : "not found"}</div>
        </div>
      </aside>

      <main className="main">
        <header className="topbar">
          <div>
            <div className="page-title">{SECTIONS.find((s) => s.id === section)?.label ?? "Settings"}</div>
            <div className="page-sub">
              {config ? <span title={config.root}>Config: {shortPath(config.root)}</span> : "Loading..."}
              {config?.files?.length ? <span className="muted"> · {config.files.length} file(s) in source tree</span> : null}
            </div>
          </div>
          <div className="topbar-actions">
            <label className="toggle-live" title="When on, changes are saved and applied to the running MangoWM immediately.">
              <input type="checkbox" checked={live} onChange={(e) => setLive(e.target.checked)} />
              <span className="toggle-ui" />
              <span>Live preview</span>
            </label>
            <button className="btn" onClick={() => load()}>Reload</button>
          </div>
        </header>

        <div className="toolbar">
          <input className="search" placeholder="Search by key, label, description, alias…" value={query} onChange={(e) => setQuery(e.target.value)} />
          <label className="check"><input type="checkbox" checked={diffOnly} onChange={(e) => setDiffOnly(e.target.checked)} /> Changed only</label>
          <div className="toolbar-spacer" />
          <button className="btn subtle" onClick={() => setPlayNonce((n) => n + 1)}>Play animation</button>
        </div>

        {err && <div className="banner error">{err}</div>}
        {notice && <div className="banner">{notice}</div>}

        <div className="content-grid">
          <section className="options-panel">
            <div className="panel-head">
              <span>{filtered.length} option{filtered.length === 1 ? "" : "s"}</span>
              {busyKey ? <span className="muted">Updating {busyKey}…</span> : <span className="muted">Last write wins · preserves comments/binds</span>}
            </div>
            <div className="options-list">
              {filtered.map((o) => (
                <OptionRow
                  key={o.key}
                  opt={o}
                  value={currentValue(o)}
                  busy={busyKey === o.key}
                  onImmediate={(v) => onImmediateChange(o, v)}
                  onSlider={(v) => onSliderChange(o, v)}
                  onReset={() => onReset(o)}
                />
              ))}
              {filtered.length === 0 && <div className="empty">No options match.</div>}
            </div>
          </section>

          <aside className="preview-panel">
            <GapsPreview opts={optsByKey} />
            <BlurPreview opts={optsByKey} />
            <AnimationPreview opts={optsByKey} playNonce={playNonce} />
            <div className="preview-card small-note">
              <div className="preview-title">Live apply behavior</div>
              <div className="preview-note">
                Toggle/select: apply immediately. Sliders/numbers: debounced 120ms.
                Values without commas use <code>mmsg dispatch setoption,&lt;key&gt;,&lt;value&gt;</code>.
                Values with commas are saved then applied via <code>mmsg dispatch reload_config</code>.
                If <code>mmsg</code> is missing or fails, the file is still saved.
              </div>
            </div>
          </aside>
        </div>
      </main>
    </div>
  );
}

function shortPath(p: string): string {
  if (!p) return "";
  const home = "/home/";
  const m = p.match(/^\/data\/data\/com\.termux\/files\/home\/(.*)/);
  if (m) return "~/" + m[1];
  if (p.startsWith(home)) return "~/" + p.slice(home.length);
  return p.length > 48 ? "…" + p.slice(-47) : p;
}

function OptionRow({ opt, value, busy, onImmediate, onSlider, onReset }: {
  opt: Opt; value: string; busy: boolean;
  onImmediate: (v: string) => void; onSlider: (v: string) => void; onReset: () => void;
}) {
  const isDiff = differsFromDefault(value, opt.default);
  return (
    <div className={`option-row ${isDiff ? "changed" : ""}`}>
      <div className="option-meta">
        <div className="option-label-line">
          <span className="option-label">{opt.label || opt.key}</span>
          <code className="option-key">{opt.key}</code>
          {isDiff && <span className="pill changed-pill">changed</span>}
          {busy && <span className="pill busy-pill">saving…</span>}
        </div>
        <div className="option-desc">{opt.description || "No description."}</div>
        <div className="option-foot">
          <span>Default: <code>{opt.default || "(empty)"}</code></span>
          <span title={opt.owner}>File: <code>{shortPath(opt.owner)}</code></span>
        </div>
      </div>
      <div className="option-control">
        <Field opt={opt} value={value} onImmediate={onImmediate} onSlider={onSlider} />
        <div className="control-actions">
          <button className="btn tiny" onClick={onReset} disabled={!isDiff && value === opt.default} title="Reset to default">Reset</button>
        </div>
      </div>
    </div>
  );
}

function differsFromDefault(value: string, def: string): boolean {
  if (value === def) return false;
  if (value.trim() === "" || def.trim() === "") return value.trim() !== def.trim();
  const nv = Number(value);
  const nd = Number(def);
  if (Number.isFinite(nv) && Number.isFinite(nd)) return nv !== nd;
  return true;
}

function Field({ opt, value, onImmediate, onSlider }: {
  opt: Opt; value: string; onImmediate: (v: string) => void; onSlider: (v: string) => void;
}) {
  switch (opt.kind) {
    case "bool": {
      const checked = ["1","true","on","yes"].includes(value.toLowerCase());
      return (
        <label className="switch">
          <input type="checkbox" checked={checked} onChange={(e) => onImmediate(e.target.checked ? "1" : "0")} />
          <span className="switch-ui" />
          <span className="switch-label">{checked ? "On" : "Off"}</span>
        </label>
      );
    }
    case "enum":
      return (
        <select className="input" value={value} onChange={(e) => onImmediate(e.target.value)}>
          {(opt.options ?? []).map((o) => <option key={o} value={o}>{o || "(empty)"}</option>)}
          {opt.options && !opt.options.includes(value) && <option value={value}>{value} (custom)</option>}
        </select>
      );
    case "color":
      return (
        <div className="color-field">
          <input type="color" className="color-swatch" value={mangoToHexColorInput(value)} onChange={(e) => onImmediate(hexColorInputToMango(e.target.value, value))} />
          <TextField className="input mono" value={value} onCommit={onImmediate} placeholder="0xRRGGBBAA" />
        </div>
      );
    case "int":
    case "float": {
      const hasRange = typeof opt.min === "number" && typeof opt.max === "number";
      const step = opt.kind === "int" ? 1 : (Math.abs((opt.max ?? 1) - (opt.min ?? 0)) <= 2 ? 0.01 : 0.1);
      return (
        <div className="num-field">
          {hasRange && (
            <input type="range" className="range" min={opt.min} max={opt.max} step={step} value={Number.isFinite(Number(value)) ? Number(value) : Number(opt.default)} onChange={(e) => onSlider(e.target.value)} />
          )}
          <NumberField value={value} step={step} min={opt.min} max={opt.max} onCommit={onImmediate} />
        </div>
      );
    }
    case "layout-array":
      return <LayoutArrayField opt={opt} value={value} onImmediate={onImmediate} />;
    case "curve":
    case "preset":
    case "string":
    default:
      return <TextField className="input mono" value={value} onCommit={onImmediate} placeholder={opt.kind === "curve" ? "e.g. 0.16,1,0.3,1" : opt.kind === "preset" ? "comma-separated numbers" : ""} />;
  }
}

function TextField({ value, onCommit, placeholder, className }: { value: string; onCommit: (v: string) => void; placeholder?: string; className?: string }) {
  const [local, setLocal] = useState(value);
  useEffect(() => { setLocal(value); }, [value]);
  return (
    <input className={className ?? "input mono"} value={local} placeholder={placeholder}
      onChange={(e) => setLocal(e.target.value)}
      onBlur={() => { if (local !== value) onCommit(local); }}
      onKeyDown={(e) => { if (e.key === "Enter") { (e.target as HTMLInputElement).blur(); } }} />
  );
}

function NumberField({ value, onCommit, step, min, max }: { value: string; onCommit: (v: string) => void; step: number; min?: number; max?: number }) {
  const [local, setLocal] = useState(value);
  useEffect(() => { setLocal(value); }, [value]);
  return (
    <input className="input mono num-input" type="number" step={step} min={min} max={max} value={local}
      onChange={(e) => setLocal(e.target.value)}
      onBlur={() => { if (local !== value) onCommit(local); }}
      onKeyDown={(e) => { if (e.key === "Enter") { (e.target as HTMLInputElement).blur(); } }} />
  );
}

function LayoutArrayField({ opt, value, onImmediate }: { opt: Opt; value: string; onImmediate: (v: string) => void }) {
  const all = opt.options && opt.options.length ? opt.options : ["tile","scroller","grid","monocle","deck","center_tile","right_tile","vertical_scroller","vertical_tile","vertical_grid","vertical_deck","dwindle","fair","vertical_fair"];
  const selected = value.split(",").map((s) => s.trim()).filter(Boolean);
  const [text, setText] = useState(value);
  useEffect(() => { setText(value); }, [value]);
  function toggle(name: string) {
    const next = selected.includes(name) ? selected.filter((x) => x !== name) : [...selected, name];
    onImmediate(next.join(","));
  }
  return (
    <div className="layout-array">
      <div className="chips">
        {all.map((name) => (
          <button key={name} type="button" className={`chip ${selected.includes(name) ? "on" : ""}`} onClick={() => toggle(name)}>{name}</button>
        ))}
      </div>
      <input className="input mono" value={text}
        onChange={(e) => setText(e.target.value)}
        onBlur={() => { if (text !== value) onImmediate(text); }}
        onKeyDown={(e) => { if (e.key === "Enter") { (e.target as HTMLInputElement).blur(); } }}
        placeholder="tile,scroller,grid,..." />
    </div>
  );
}
