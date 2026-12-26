import type { CSSProperties } from "react";
import { mangoToCss } from "../lib/color";
import type { Opt } from "../lib/types";

function num(opts: Record<string, Opt>, key: string, fallback: number): number {
  const v = opts[key]?.value ?? String(fallback);
  const n = Number(v);
  return Number.isFinite(n) ? n : fallback;
}
function str(opts: Record<string, Opt>, key: string, fallback: string): string {
  return opts[key]?.value ?? fallback;
}
function bool(opts: Record<string, Opt>, key: string, fallback = false): boolean {
  const v = str(opts, key, fallback ? "1" : "0").toLowerCase();
  return v === "1" || v === "true" || v === "on" || v === "yes";
}

export function GapsPreview({ opts }: { opts: Record<string, Opt> }) {
  const inner = num(opts, "gap_inner_horizontal", 5);
  const outer = num(opts, "gap_outer_horizontal", 10);
  const iv = num(opts, "gap_inner_vertical", inner);
  const ov = num(opts, "gap_outer_vertical", outer);
  const border = num(opts, "border_px", 2);
  const radius = num(opts, "border_radius", 10);
  const noBorderSingle = bool(opts, "no_border_when_single");
  const smartGaps = bool(opts, "smart_gaps");
  const focus = mangoToCss(str(opts, "focus_color", "0x005577ff"));
  const unfocus = mangoToCss(str(opts, "border_color", "0x444444ff"));
  const rootBg = mangoToCss(str(opts, "root_color", "0x201b14ff"));

  // demo: 2 windows normally, 1 when smart gaps conceptually (show both modes label)
  const wins = smartGaps ? 1 : 2;
  return (
    <div className="preview-card">
      <div className="preview-title">Gaps & borders</div>
      <div className="preview-sub">Live values: inner {inner}/{iv} · outer {outer}/{ov} · border {border}px · radius {radius}</div>
      <div className="mini-desktop" style={{ background: rootBg, padding: `${Math.max(4, ov / 2)}px ${Math.max(4, outer / 2)}px` }}>
        <div className="mini-bar">
          <span className="mini-dot" />
          <span className="mini-bar-title">MangoWM</span>
          <span className="mini-bar-right">vol  wifi</span>
        </div>
        <div className="mini-windows" style={{ gap: `${Math.max(2, inner / 2)}px` }}>
          <div className="mini-win focused" style={{
            border: `${noBorderSingle && wins === 1 ? 0 : Math.max(1, border / 2)}px solid ${focus}`,
            borderRadius: `${Math.max(2, radius / 2)}px`,
          }}>
            <div className="mini-win-title">focused</div>
            <div className="mini-win-body"><code>~/config</code></div>
          </div>
          {wins > 1 && <div className="mini-win" style={{
            border: `${Math.max(1, border / 2)}px solid ${unfocus}`,
            borderRadius: `${Math.max(2, radius / 2)}px`,
          }}>
            <div className="mini-win-title muted">unfocused</div>
            <div className="mini-win-body muted">preview</div>
          </div>}
        </div>
      </div>
      <div className="preview-note">
        {smartGaps ? "smart_gaps: gaps/borders hidden for a single window (demo shows 1 window)." : "smart_gaps off: multiple windows shown."}
        {noBorderSingle ? " no_border_when_single on." : ""}
      </div>
    </div>
  );
}

export function BlurPreview({ opts }: { opts: Record<string, Opt> }) {
  const enabled = bool(opts, "blur", true);
  const radius = num(opts, "blur_params_radius", 5);
  const brightness = num(opts, "blur_params_brightness", 0.9);
  const contrast = num(opts, "blur_params_contrast", 0.9);
  const saturation = num(opts, "blur_params_saturation", 1.2);
  const noise = num(opts, "blur_params_noise", 0.02);
  const opacity = num(opts, "focused_opacity", 1);
  const unfocusedOpacity = num(opts, "unfocused_opacity", 1);
  const corner = num(opts, "border_radius", 10);
  const shadows = bool(opts, "shadows", false);
  const shadowSize = num(opts, "shadows_size", 10);
  const shadowBlur = num(opts, "shadows_blur", 15);
  const shadowColor = mangoToCss(str(opts, "shadows_color", "0x000000ff"));

  const filter = enabled
    ? `blur(${Math.max(0, radius)}px) brightness(${brightness}) contrast(${contrast}) saturate(${saturation})`
    : "none";
  const noiseAlpha = Math.min(0.35, Math.max(0, noise * 4));

  return (
    <div className="preview-card">
      <div className="preview-title">Blur & glass</div>
      <div className="preview-sub">Approximation (browser backdrop-filter), not compositor-accurate.</div>
      <div className="blur-scene">
        <div className="blur-wallpaper">
          <div className="blob blob-a" />
          <div className="blob blob-b" />
          <div className="blob blob-c" />
        </div>
        <div className="blur-panel" style={{
          backdropFilter: filter,
          WebkitBackdropFilter: filter,
          borderRadius: `${Math.max(4, corner / 1.5)}px`,
          opacity,
          boxShadow: shadows ? `0 ${Math.max(0, shadowSize / 3)}px ${Math.max(0, shadowBlur / 2)}px ${shadowColor}` : "none",
        }}>
          <div className="blur-panel-header">Panel</div>
          <div className="blur-panel-line" />
          <div className="blur-panel-line short" />
          <div className="blur-noise" style={{ opacity: noiseAlpha }} />
        </div>
        <div className="blur-panel small" style={{
          backdropFilter: filter,
          WebkitBackdropFilter: filter,
          borderRadius: `${Math.max(4, corner / 1.5)}px`,
          opacity: unfocusedOpacity,
          boxShadow: shadows ? `0 ${Math.max(0, shadowSize / 3)}px ${Math.max(0, shadowBlur / 2)}px ${shadowColor}` : "none",
        }}>
          <div className="blur-panel-header muted">Unfocused</div>
          <div className="blur-panel-line" />
        </div>
      </div>
      <div className="preview-note">
        blur {enabled ? "on" : "off"} · radius {radius} · noise {noise} (visual hint only) · shadow {shadows ? "on" : "off"}
      </div>
    </div>
  );
}

function curveToBezier(name: string, fallback = "0.16, 1, 0.3, 1"): string {
  // Common named curves; mango may use custom bezier points as curve value.
  const named: Record<string, string> = {
    ease: "0.25, 0.1, 0.25, 1",
    "ease-in": "0.42, 0, 1, 1",
    "ease-out": "0, 0, 0.58, 1",
    "ease-in-out": "0.42, 0, 0.58, 1",
    linear: "0, 0, 1, 1",
  };
  const v = (name || "").trim();
  if (named[v]) return named[v];
  // if it looks like "x1,y1,x2,y2"
  const parts = v.split(",").map((s) => Number(s.trim()));
  if (parts.length === 4 && parts.every((n) => Number.isFinite(n))) return parts.join(", ");
  return fallback;
}

export function AnimationPreview({ opts, playNonce }: { opts: Record<string, Opt>; playNonce: number }) {
  const enabled = bool(opts, "animations", true);
  const typeOpen = str(opts, "animation_type_open", "slide");
  const typeClose = str(opts, "animation_type_close", "slide");
  const duration = Math.max(0, num(opts, "animation_duration_open", 400));
  const curve = curveToBezier(str(opts, "animation_curve_open", "0.16,1,0.3,1"));
  const zoomInitial = num(opts, "zoom_initial_ratio", 0.5);
  const fadeBegin = num(opts, "fade_in_begin_opacity", 0.5);
  const radius = num(opts, "border_radius", 10);
  const focus = mangoToCss(str(opts, "focus_color", "0x005577ff"));

  // playNonce forces re-mount/animation restart
  const style: CSSProperties = {
    borderRadius: `${Math.max(4, radius / 1.5)}px`,
    borderColor: focus,
    // CSS custom props consumed by keyframes
    ["--dur" as any]: `${duration}ms`,
    ["--bez" as any]: `cubic-bezier(${curve})`,
    ["--zoom" as any]: String(zoomInitial),
    ["--fade" as any]: String(fadeBegin),
  };

  const animName = !enabled || typeOpen === "none" ? "none"
    : typeOpen === "zoom" ? "demoZoom"
    : typeOpen === "fade" ? "demoFade"
    : "demoSlide"; // slide default

  const animStyle: CSSProperties = {
    ...style,
    animation: animName === "none" ? "none" : `${animName} var(--dur) var(--bez) both`,
  };

  return (
    <div className="preview-card">
      <div className="preview-title">Animations</div>
      <div className="preview-sub">Plays on change / play. Uses open type + duration + curve.</div>
      <div className="anim-stage">
        <div className="anim-ghost" style={{ borderRadius: style.borderRadius }} />
        <div key={playNonce} className="anim-window" style={animStyle}>
          <div className="mini-win-title">window</div>
          <div className="mini-win-body">open: {typeOpen} · close: {typeClose}</div>
        </div>
      </div>
      <div className="preview-note">
        {enabled ? `animations on · ${duration}ms · cubic-bezier(${curve})` : "animations off (static preview)"}
      </div>
    </div>
  );
}
