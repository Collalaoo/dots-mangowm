// @generated from mangowm.github.io packages/config schema (mango 0.18.6)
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

export const MANGO_VERSION = "0.18.6";

export const CATEGORY_LABELS: Record<string, string> = {
  "window": "Window Management",
  "focus": "Focus & Movement",
  "floating": "Floating Windows",
  "group": "Window Groups",
  "scratchpad": "Scratchpad",
  "tag": "Tags",
  "monitor": "Monitors",
  "layout": "Layouts",
  "input": "Input",
  "bindings": "Bindings",
  "appearance": "Appearance",
  "animation": "Animations",
  "behaviour": "Behaviour",
  "geometry": "Geometry",
  "rules": "Rules",
  "autostart": "Autostart",
  "environment": "Environment",
  "system": "System",
  "security": "Security"
};

export const CATEGORY_ORDER: string[] = [
  "appearance",
  "animation",
  "layout",
  "behaviour",
  "focus",
  "input",
  "window",
  "floating",
  "scratchpad",
  "tag",
  "monitor",
  "rules",
  "autostart",
  "environment",
  "system",
  "security"
];

export const LAYOUTS: string[] = [
  "tile",
  "scroller",
  "grid",
  "monocle",
  "deck",
  "center_tile",
  "right_tile",
  "vertical_scroller",
  "vertical_tile",
  "vertical_grid",
  "vertical_deck",
  "dwindle",
  "fair",
  "vertical_fair"
];

export const OPTIONS: Opt[] = [
  {
    "key": "animations",
    "kind": "bool",
    "default": "1",
    "label": "Enable Animations",
    "description": "Toggle window animations. Gesture transitions still animate when this is off.",
    "category": "animation",
    "aliases": "animate, animation master, toggle animations"
  },
  {
    "key": "layer_animations",
    "kind": "bool",
    "default": "0",
    "label": "Layer Animations",
    "description": "Animate layer-shell surfaces such as panels and notifications. Requires animations.",
    "category": "animation",
    "aliases": "layer animate, panel animations, notification animations"
  },
  {
    "key": "animation_type_open",
    "kind": "enum",
    "default": "",
    "label": "Open Animation Type",
    "description": "Open animation for windows. Unset uses slide; none disables it.",
    "category": "animation",
    "aliases": "open animation, window open, appear animation",
    "options": [
      "",
      "none",
      "fade",
      "slide",
      "zoom"
    ]
  },
  {
    "key": "animation_type_close",
    "kind": "enum",
    "default": "",
    "label": "Close Animation Type",
    "description": "Close animation for windows. Unset uses zoom; none disables it.",
    "category": "animation",
    "aliases": "close animation, window close, disappear animation",
    "options": [
      "",
      "none",
      "fade",
      "slide",
      "zoom"
    ]
  },
  {
    "key": "layer_animation_type_open",
    "kind": "enum",
    "default": "",
    "label": "Layer Open Animation Type",
    "description": "Open animation for layer surfaces. Unset only fades; none disables it.",
    "category": "animation",
    "aliases": "layer open, panel appear, notification open",
    "options": [
      "",
      "none",
      "fade",
      "slide",
      "zoom"
    ]
  },
  {
    "key": "layer_animation_type_close",
    "kind": "enum",
    "default": "",
    "label": "Layer Close Animation Type",
    "description": "Close animation for layer surfaces. Unset only fades; none disables it.",
    "category": "animation",
    "aliases": "layer close, panel disappear, notification close",
    "options": [
      "",
      "none",
      "fade",
      "slide",
      "zoom"
    ]
  },
  {
    "key": "animation_fade_in",
    "kind": "bool",
    "default": "1",
    "label": "Fade In",
    "description": "Fade windows in when they appear.",
    "category": "animation",
    "aliases": "fade on open, fade appear"
  },
  {
    "key": "animation_fade_out",
    "kind": "bool",
    "default": "1",
    "label": "Fade Out",
    "description": "Fade windows out when they close.",
    "category": "animation",
    "aliases": "fade on close, fade disappear"
  },
  {
    "key": "tag_animation_direction",
    "kind": "enum",
    "default": "1",
    "label": "Tag Animation Direction",
    "description": "Tag-switch animation direction: 1 horizontal, 0 vertical.",
    "category": "animation",
    "aliases": "tag switch, tag direction",
    "options": [
      "1",
      "0"
    ]
  },
  {
    "key": "zoom_initial_ratio",
    "kind": "float",
    "default": "0.4",
    "label": "Zoom Initial Ratio",
    "description": "Initial scale for zoom animations (0.1-1.0).",
    "category": "animation",
    "aliases": "zoom start, zoom begin, initial zoom",
    "min": 0.1,
    "max": 1
  },
  {
    "key": "zoom_end_ratio",
    "kind": "float",
    "default": "0.8",
    "label": "Zoom End Ratio",
    "description": "Final scale for zoom animations (0.1-1.0).",
    "category": "animation",
    "aliases": "zoom finish, zoom target, final zoom",
    "min": 0.1,
    "max": 1
  },
  {
    "key": "fade_in_begin_opacity",
    "kind": "float",
    "default": "0.5",
    "label": "Fade In Start Opacity",
    "description": "Initial opacity for fade-in animations (0.0-1.0).",
    "category": "animation",
    "aliases": "fade in begin, fade start, opacity start",
    "min": 0,
    "max": 1
  },
  {
    "key": "fade_out_begin_opacity",
    "kind": "float",
    "default": "0.5",
    "label": "Fade Out Start Opacity",
    "description": "Initial opacity for fade-out animations (0.0-1.0).",
    "category": "animation",
    "aliases": "fade out begin, fade end, opacity end",
    "min": 0,
    "max": 1
  },
  {
    "key": "animation_duration_move",
    "kind": "int",
    "default": "500",
    "label": "Move Duration",
    "description": "Duration of window move/resize animations in milliseconds (0-50000).",
    "category": "animation",
    "aliases": "move speed, move time, move ms",
    "min": 0,
    "max": 50000
  },
  {
    "key": "animation_duration_open",
    "kind": "int",
    "default": "400",
    "label": "Open Duration",
    "description": "Duration of window open animations in milliseconds (0-50000).",
    "category": "animation",
    "aliases": "open speed, open time, open ms",
    "min": 0,
    "max": 50000
  },
  {
    "key": "animation_duration_tag",
    "kind": "int",
    "default": "300",
    "label": "Tag Switch Duration",
    "description": "Duration of tag-switch animations in milliseconds (0-50000).",
    "category": "animation",
    "aliases": "tag speed, tag time, tag ms, tag switch",
    "min": 0,
    "max": 50000
  },
  {
    "key": "animation_duration_close",
    "kind": "int",
    "default": "300",
    "label": "Close Duration",
    "description": "Duration of window close animations in milliseconds (0-50000).",
    "category": "animation",
    "aliases": "close speed, close time, close ms",
    "min": 0,
    "max": 50000
  },
  {
    "key": "animation_duration_focus",
    "kind": "int",
    "default": "0",
    "label": "Focus Duration",
    "description": "Opacity transition duration when focus changes, in milliseconds (0-50000).",
    "category": "animation",
    "aliases": "focus speed, focus time, focus ms",
    "min": 0,
    "max": 50000
  },
  {
    "key": "animation_curve_move",
    "kind": "curve",
    "default": "0.46,1,0.29,0.99",
    "label": "Move Curve",
    "description": "Cubic bezier curve for move/resize animations (x1,y1,x2,y2).",
    "category": "animation",
    "aliases": "move easing, move bezier, move control points"
  },
  {
    "key": "animation_curve_open",
    "kind": "curve",
    "default": "0.46,1,0.29,0.99",
    "label": "Open Curve",
    "description": "Cubic bezier curve for window open animations (x1,y1,x2,y2).",
    "category": "animation",
    "aliases": "open easing, open bezier, open control points"
  },
  {
    "key": "animation_curve_tag",
    "kind": "curve",
    "default": "0.46,1,0.29,0.99",
    "label": "Tag Switch Curve",
    "description": "Cubic bezier curve for tag-switch animations (x1,y1,x2,y2).",
    "category": "animation",
    "aliases": "tag easing, tag bezier, tag control points, tag curve"
  },
  {
    "key": "animation_curve_close",
    "kind": "curve",
    "default": "0.46,1,0.29,0.99",
    "label": "Close Curve",
    "description": "Cubic bezier curve for window close animations (x1,y1,x2,y2).",
    "category": "animation",
    "aliases": "close easing, close bezier, close control points"
  },
  {
    "key": "animation_curve_focus",
    "kind": "curve",
    "default": "0.46,1,0.29,0.99",
    "label": "Focus Curve",
    "description": "Bezier curve for the focus opacity transition (x1,y1,x2,y2).",
    "category": "animation",
    "aliases": "focus easing, focus bezier, focus control points"
  },
  {
    "key": "animation_curve_opacity_fade_in",
    "kind": "curve",
    "default": "0.46,1,0.29,0.99",
    "label": "Fade In Curve",
    "description": "Cubic bezier curve for fade-in opacity animations (x1,y1,x2,y2).",
    "category": "animation",
    "aliases": "fade in easing, fade in bezier, fade in control points"
  },
  {
    "key": "animation_curve_opacity_fade_out",
    "kind": "curve",
    "default": "0.5,0.5,0.5,0.5",
    "label": "Fade Out Curve",
    "description": "Cubic bezier curve for fade-out opacity animations (x1,y1,x2,y2).",
    "category": "animation",
    "aliases": "fade out easing, fade out bezier, fade out control points"
  },
  {
    "key": "scroller_structs",
    "kind": "int",
    "default": "20",
    "label": "Scroller Side Margin",
    "description": "Pixels reserved on each side of the scroller area (0-1000).",
    "category": "layout",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "scroller_default_proportion",
    "kind": "float",
    "default": "0.9",
    "label": "Default Proportion",
    "description": "Default width proportion for new windows in the scroller layout.",
    "category": "layout",
    "aliases": "",
    "min": 0.1,
    "max": 1
  },
  {
    "key": "scroller_default_proportion_single",
    "kind": "float",
    "default": "1",
    "label": "Single Window Proportion",
    "description": "Width proportion for a tag with one window. Requires scroller_ignore_proportion_single=0.",
    "category": "layout",
    "aliases": "",
    "min": 0.1,
    "max": 1
  },
  {
    "key": "scroller_ignore_proportion_single",
    "kind": "bool",
    "default": "1",
    "label": "Ignore Single-Window Proportion",
    "description": "Ignore scroller_default_proportion_single when the tag has one window.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "scroller_focus_center",
    "kind": "bool",
    "default": "0",
    "label": "Scroller Focus Center",
    "description": "Always center the focused window in the scroller viewport.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "scroller_prefer_center",
    "kind": "bool",
    "default": "0",
    "label": "Scroller Prefer Center",
    "description": "Center the focused window only when it was outside the viewport.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "scroller_prefer_overspread",
    "kind": "bool",
    "default": "1",
    "label": "Prefer Overspread",
    "description": "Focused edge window fills unused space. Overrides scroller_focus_center and scroller_prefer_center.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "edge_scroller_pointer_focus",
    "kind": "bool",
    "default": "1",
    "label": "Edge Pointer Focus",
    "description": "Focus scroller windows that are partly off-screen.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "edge_scroller_focus_allow_speed",
    "kind": "float",
    "default": "0",
    "label": "Edge Focus Speed",
    "description": "Minimum pointer speed required before edge focus triggers (0-1000).",
    "category": "layout",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "focus_cross_monitor",
    "kind": "bool",
    "default": "0",
    "label": "Cross-Monitor Focus",
    "description": "Let directional focus cross monitor boundaries.",
    "category": "behaviour",
    "aliases": "multi-monitor focus, across monitors"
  },
  {
    "key": "focus_direction_only_zone_overlap",
    "kind": "bool",
    "default": "1",
    "label": "Focus Direction Zone Overlap",
    "description": "Directional focus only picks windows overlapping the current window on the perpendicular axis.",
    "category": "focus",
    "aliases": ""
  },
  {
    "key": "exchange_cross_monitor",
    "kind": "bool",
    "default": "0",
    "label": "Cross-Monitor Exchange",
    "description": "Let exchange_client and move_client cross monitor boundaries.",
    "category": "behaviour",
    "aliases": "swap across monitors, exchange"
  },
  {
    "key": "scratchpad_cross_monitor",
    "kind": "bool",
    "default": "0",
    "label": "Scratchpad Cross Monitor",
    "description": "Share the scratchpad pool across all monitors.",
    "category": "scratchpad",
    "aliases": "scratchpad across monitors"
  },
  {
    "key": "special_tag_cross_monitor",
    "kind": "bool",
    "default": "0",
    "label": "Special Tag Cross Monitor",
    "description": "Move windows from other monitors' special tags to the monitor where the special tag is activated and apply the same special-tag layout. Floating windows are rescaled and centered.",
    "category": "scratchpad",
    "aliases": "special tag across monitors, special workspace across monitors"
  },
  {
    "key": "focus_cross_tag",
    "kind": "bool",
    "default": "0",
    "label": "Cross-Tag Focus",
    "description": "Let directional focus cross tag boundaries.",
    "category": "behaviour",
    "aliases": "across tags, tag crossing"
  },
  {
    "key": "view_current_to_back",
    "kind": "bool",
    "default": "0",
    "label": "View Current to Back",
    "description": "Viewing the current tag switches to the previously viewed tag.",
    "category": "tag",
    "aliases": "send to back, background, tag back"
  },
  {
    "key": "blur",
    "kind": "bool",
    "default": "0",
    "label": "Enable Blur",
    "description": "Toggle background blur behind windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "blur_layer",
    "kind": "bool",
    "default": "0",
    "label": "Blur Layer Surfaces",
    "description": "Apply blur to layer-shell surfaces (panels, notifications). Requires blur.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "blur_optimized",
    "kind": "bool",
    "default": "1",
    "label": "Optimized Blur",
    "description": "Cache the wallpaper and background for faster blur.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "border_radius",
    "kind": "int",
    "default": "0",
    "label": "Border Radius",
    "description": "Corner radius in pixels.",
    "category": "appearance",
    "aliases": "rounded, corners, rounding",
    "min": 0,
    "max": 100
  },
  {
    "key": "blur_params_num_passes",
    "kind": "int",
    "default": "1",
    "label": "Blur Passes",
    "description": "Number of blur iterations.",
    "category": "appearance",
    "aliases": "iterations, quality",
    "min": 0,
    "max": 10
  },
  {
    "key": "blur_params_radius",
    "kind": "int",
    "default": "5",
    "label": "Blur Radius",
    "description": "Pixel radius of the blur kernel.",
    "category": "appearance",
    "aliases": "size, spread",
    "min": 0,
    "max": 100
  },
  {
    "key": "blur_params_noise",
    "kind": "float",
    "default": "0.02",
    "label": "Blur Noise",
    "description": "Noise level added to the blur.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 1
  },
  {
    "key": "blur_params_brightness",
    "kind": "float",
    "default": "0.9",
    "label": "Blur Brightness",
    "description": "Brightness multiplier for the blurred layer.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 2
  },
  {
    "key": "blur_params_contrast",
    "kind": "float",
    "default": "0.9",
    "label": "Blur Contrast",
    "description": "Contrast multiplier for the blurred layer.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 2
  },
  {
    "key": "blur_params_saturation",
    "kind": "float",
    "default": "1.2",
    "label": "Blur Saturation",
    "description": "Saturation multiplier for the blurred layer.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 2
  },
  {
    "key": "shadows",
    "kind": "bool",
    "default": "0",
    "label": "Enable Shadows",
    "description": "Render drop shadows behind windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "shadow_only_floating",
    "kind": "bool",
    "default": "1",
    "label": "Floating Shadows Only",
    "description": "Only draw shadows for floating windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "layer_shadows",
    "kind": "bool",
    "default": "0",
    "label": "Layer Shadows",
    "description": "Draw shadows under layer-shell surfaces. Requires shadows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "shadows_size",
    "kind": "int",
    "default": "10",
    "label": "Shadow Size",
    "description": "How far the shadow extends beyond window edges.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 100
  },
  {
    "key": "shadows_blur",
    "kind": "int",
    "default": "15",
    "label": "Shadow Softness",
    "description": "Gaussian blur sigma for softer shadows.",
    "category": "appearance",
    "aliases": "feather",
    "min": 0,
    "max": 100
  },
  {
    "key": "shadows_position_x",
    "kind": "int",
    "default": "0",
    "label": "Shadow Offset X",
    "description": "Horizontal shadow offset.",
    "category": "appearance",
    "aliases": "",
    "min": -1000,
    "max": 1000
  },
  {
    "key": "shadows_position_y",
    "kind": "int",
    "default": "0",
    "label": "Shadow Offset Y",
    "description": "Vertical shadow offset.",
    "category": "appearance",
    "aliases": "",
    "min": -1000,
    "max": 1000
  },
  {
    "key": "single_scratchpad",
    "kind": "bool",
    "default": "1",
    "label": "Single Scratchpad",
    "description": "Show only one scratchpad window (named or standard) at a time.",
    "category": "scratchpad",
    "aliases": "scratchpad single"
  },
  {
    "key": "xwayland_persistence",
    "kind": "bool",
    "default": "1",
    "label": "XWayland Persistence",
    "description": "Keep XWayland running even when no X11 clients are active.",
    "category": "behaviour",
    "aliases": "xwayland, x11, compat, keep alive"
  },
  {
    "key": "xwayland_ignore_scale",
    "kind": "bool",
    "default": "0",
    "label": "Ignore XWayland Scale",
    "description": "Make XWayland use physical pixels instead of the output scale.",
    "category": "behaviour",
    "aliases": "ignore scaling, x11 scale, integer scaling"
  },
  {
    "key": "sync_obj_enable",
    "kind": "bool",
    "default": "1",
    "label": "Sync Objects",
    "description": "Use DRM sync object timelines. Requires a restart.",
    "category": "behaviour",
    "aliases": "sync, drm, timeline, syncobj, gpu"
  },
  {
    "key": "tag_carousel",
    "kind": "bool",
    "default": "0",
    "label": "Tag Carousel",
    "description": "Tags wrap around in a carousel.",
    "category": "tag",
    "aliases": "wrap tags, tag wrap, carousel"
  },
  {
    "key": "allow_tearing",
    "kind": "enum",
    "default": "0",
    "label": "Allow Tearing",
    "description": "Tearing policy: 0 off, 1 any window, 2 fullscreen only.",
    "category": "behaviour",
    "aliases": "tearing, tear, vsync, async, page flip",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "hdr_depth",
    "kind": "enum",
    "default": "2",
    "label": "HDR Render Depth",
    "description": "HDR render depth: 0 auto, 1 force 8-bit, 2 force 10-bit.",
    "category": "behaviour",
    "aliases": "hdr, bit depth, high dynamic range, color depth",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "allow_shortcuts_inhibit",
    "kind": "bool",
    "default": "1",
    "label": "Allow Shortcut Inhibition",
    "description": "Let apps suspend compositor keybindings.",
    "category": "security",
    "aliases": "inhibit shortcuts, grab, keyboard grab, protocol"
  },
  {
    "key": "disable_middle_paste",
    "kind": "bool",
    "default": "0",
    "label": "Disable Middle Paste",
    "description": "Disable middle-click paste by turning off primary selection for Wayland apps.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "allow_lock_transparent",
    "kind": "bool",
    "default": "0",
    "label": "Allow Lock Transparent",
    "description": "Permit transparent/translucent lockscreens.",
    "category": "security",
    "aliases": "transparent lock, lockscreen transparency, lockscreen"
  },
  {
    "key": "auto_reload_config",
    "kind": "bool",
    "default": "1",
    "label": "Auto Reload Config",
    "description": "Reload when the main config or a sourced file changes.",
    "category": "system",
    "aliases": ""
  },
  {
    "key": "no_border_when_single",
    "kind": "bool",
    "default": "0",
    "label": "No Border When Single",
    "description": "Remove borders when only one window is visible.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "no_radius_when_single",
    "kind": "bool",
    "default": "0",
    "label": "No Corner Radius When Single",
    "description": "Remove corner radius when only one window is visible.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "monocle_no_border",
    "kind": "bool",
    "default": "0",
    "label": "Monocle No Border",
    "description": "Remove borders in monocle layout.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "monocle_no_gap",
    "kind": "bool",
    "default": "0",
    "label": "Monocle No Gap",
    "description": "Remove gaps in monocle layout.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "monocle_no_radius",
    "kind": "bool",
    "default": "0",
    "label": "Monocle No Radius",
    "description": "Remove corner radius in monocle layout.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "snap_distance",
    "kind": "int",
    "default": "30",
    "label": "Snap Distance",
    "description": "Maximum snap distance in pixels for floating windows (0-99999).",
    "category": "behaviour",
    "aliases": "snapping, snap threshold, edge snap",
    "min": 0,
    "max": 99999
  },
  {
    "key": "enable_floating_snap",
    "kind": "bool",
    "default": "0",
    "label": "Floating Snap",
    "description": "Snap floating windows to screen edges and other visible floating windows.",
    "category": "behaviour",
    "aliases": "snap, floating snap, window snap"
  },
  {
    "key": "float_full_to_top",
    "kind": "bool",
    "default": "0",
    "label": "Shared Top Layer",
    "description": "One layer for fullscreen, floating, and layer-shell top windows. The last raised window is on top.",
    "category": "floating",
    "aliases": ""
  },
  {
    "key": "drag_tile_to_tile",
    "kind": "bool",
    "default": "1",
    "label": "Tile-to-Tile Drag",
    "description": "Reorder tiled windows by dragging.",
    "category": "behaviour",
    "aliases": "tile drag, reorder, swap tiles"
  },
  {
    "key": "drag_tile_small",
    "kind": "bool",
    "default": "1",
    "label": "Small Tile Preview",
    "description": "Shrink dragged tile to a small thumbnail.",
    "category": "behaviour",
    "aliases": "tile thumbnail, drag preview, mini tile"
  },
  {
    "key": "swipe_min_threshold",
    "kind": "int",
    "default": "1",
    "label": "Swipe Minimum Threshold",
    "description": "Minimum distance in pixels to trigger a swipe gesture (1-1000).",
    "category": "input",
    "aliases": "swipe, gesture threshold, swipe sensitivity",
    "min": 1,
    "max": 1000
  },
  {
    "key": "gesture_live",
    "kind": "bool",
    "default": "1",
    "label": "Live Gestures",
    "description": "Update tag, focus, and overview transitions while fingers move, not only after release.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "gesture_swipe_distance",
    "kind": "int",
    "default": "300",
    "label": "Swipe Distance",
    "description": "Finger travel (px) that corresponds to one full page transition.",
    "category": "input",
    "aliases": "",
    "min": 32,
    "max": 4096
  },
  {
    "key": "gesture_swipe_cancel_ratio",
    "kind": "float",
    "default": "0.5",
    "label": "Swipe Cancel Ratio",
    "description": "Fraction of the last page to drag before release commits the swipe.",
    "category": "input",
    "aliases": "",
    "min": 0.05,
    "max": 0.95
  },
  {
    "key": "gesture_swipe_min_speed_to_force",
    "kind": "float",
    "default": "10",
    "label": "Swipe Force Speed",
    "description": "Average speed per event (px) that commits the swipe below the cancel ratio.",
    "category": "input",
    "aliases": "",
    "min": 0
  },
  {
    "key": "focused_opacity",
    "kind": "float",
    "default": "1",
    "label": "Focused Opacity",
    "description": "Opacity of the currently focused window.",
    "category": "appearance",
    "aliases": "transparency, alpha",
    "min": 0,
    "max": 1
  },
  {
    "key": "unfocused_opacity",
    "kind": "float",
    "default": "1",
    "label": "Unfocused Opacity",
    "description": "Opacity of unfocused windows.",
    "category": "appearance",
    "aliases": "transparency, alpha",
    "min": 0,
    "max": 1
  },
  {
    "key": "xkb_rules_rules",
    "kind": "string",
    "default": "",
    "label": "XKB Rules",
    "description": "XKB rules file.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "xkb_rules_model",
    "kind": "string",
    "default": "",
    "label": "XKB Model",
    "description": "Keyboard model for XKB.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "xkb_rules_layout",
    "kind": "string",
    "default": "",
    "label": "XKB Layout",
    "description": "Keyboard layout codes, for example 'us' or 'us,ru'.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "xkb_rules_variant",
    "kind": "string",
    "default": "",
    "label": "XKB Variant",
    "description": "Keyboard layout variant.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "xkb_rules_options",
    "kind": "string",
    "default": "",
    "label": "XKB Options",
    "description": "XKB options, for example 'ctrl:nocaps'.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "scroller_proportion_preset",
    "kind": "preset",
    "default": "",
    "label": "Proportion Presets",
    "description": "Preset width proportions (0.1-1.0) cycled by switch_proportion_preset.",
    "category": "layout",
    "aliases": "preset, proportion list, quick proportion"
  },
  {
    "key": "circle_layout",
    "kind": "layout-array",
    "default": "",
    "label": "Circle Layout",
    "description": "Ordered layouts cycled by switch_layout.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "new_is_master",
    "kind": "bool",
    "default": "1",
    "label": "New Windows as Master",
    "description": "New windows open in the master area instead of the stack.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "default_master_factor",
    "kind": "float",
    "default": "0.55",
    "label": "Master Area Factor",
    "description": "Master area size: width in horizontal layouts, height in vertical layouts (0.1-0.9).",
    "category": "layout",
    "aliases": "",
    "min": 0.1,
    "max": 0.9
  },
  {
    "key": "default_master_count",
    "kind": "int",
    "default": "1",
    "label": "Number of Masters",
    "description": "Number of windows in the master area.",
    "category": "layout",
    "aliases": "",
    "min": 1,
    "max": 1000
  },
  {
    "key": "tag_num",
    "kind": "int",
    "default": "9",
    "label": "Number of Tags",
    "description": "Number of tags (1-31).",
    "category": "tag",
    "aliases": "tag count, number of tags, tags count",
    "min": 1,
    "max": 31
  },
  {
    "key": "tag_gather",
    "kind": "bool",
    "default": "0",
    "label": "Gather Tags",
    "description": "Compact occupied tags to consecutive numbers starting at 1. The current view follows.",
    "category": "tag",
    "aliases": "compact tags, remove gaps, tag compaction"
  },
  {
    "key": "center_master_overspread",
    "kind": "bool",
    "default": "0",
    "label": "Center Master Overspread",
    "description": "In center_tile, let the master area fill the screen when there are no stack windows.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "center_when_single_stack",
    "kind": "bool",
    "default": "1",
    "label": "Center Master With One Stack Window",
    "description": "Center the master when the stack has only one window.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "dwindle_vertical_split",
    "kind": "enum",
    "default": "1",
    "label": "Vertical Split",
    "description": "Where a new window goes in a vertical split: 0 follows the cursor, 1 below, 2 above.",
    "category": "layout",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "dwindle_horizontal_split",
    "kind": "enum",
    "default": "1",
    "label": "Horizontal Split",
    "description": "Where a new window goes in a horizontal split: 0 follows the cursor, 1 right, 2 left.",
    "category": "layout",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "dwindle_preserve_split",
    "kind": "bool",
    "default": "0",
    "label": "Dwindle Preserve Split",
    "description": "Keep the sibling split geometry when a window closes.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "dwindle_smart_split",
    "kind": "bool",
    "default": "0",
    "label": "Dwindle Smart Split",
    "description": "Choose the split direction from the cursor position inside the focused window.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "dwindle_smart_resize",
    "kind": "bool",
    "default": "0",
    "label": "Smart Resize",
    "description": "When dragging a split, move it toward the cursor regardless of which side was grabbed.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "dwindle_drop_simple_split",
    "kind": "bool",
    "default": "1",
    "label": "Dwindle Drop Simple Split",
    "description": "Use a 2-zone drop preview that follows dwindle_split_ratio instead of four quadrants.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "dwindle_manual_split",
    "kind": "bool",
    "default": "0",
    "label": "Manual Split",
    "description": "Use the direction set by dwindle_toggle_split_direction for new splits.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "dwindle_split_ratio",
    "kind": "float",
    "default": "0.5",
    "label": "Split Ratio",
    "description": "Proportion of space for the first child when splitting.",
    "category": "layout",
    "aliases": "",
    "min": 0.05,
    "max": 0.95
  },
  {
    "key": "hotarea_size",
    "kind": "int",
    "default": "10",
    "label": "Hotarea Size",
    "description": "Size of the corner activation zone in pixels (1-1000).",
    "category": "layout",
    "aliases": "corner size, activation zone, hot corner size",
    "min": 1,
    "max": 1000
  },
  {
    "key": "hotarea_corner",
    "kind": "enum",
    "default": "2",
    "label": "Hotarea Corner",
    "description": "Screen corner for the overview hotarea: 0 top-left, 1 top-right, 2 bottom-left, 3 bottom-right.",
    "category": "layout",
    "aliases": "corner, hot corner position, activation corner",
    "options": [
      "0",
      "1",
      "2",
      "3"
    ]
  },
  {
    "key": "enable_hotarea",
    "kind": "bool",
    "default": "0",
    "label": "Enable Hotarea",
    "description": "Activate overview by moving the cursor to a screen corner.",
    "category": "layout",
    "aliases": "hot corner, corner action, overview hot corner"
  },
  {
    "key": "hotarea_disable_on_fullscreen",
    "kind": "bool",
    "default": "1",
    "label": "Hotarea Disable On Fullscreen",
    "description": "Do not trigger the hot area while a fullscreen window is focused.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "overview_gap_inner",
    "kind": "int",
    "default": "5",
    "label": "Overview Inner Gap",
    "description": "Gap between overview cards (0-1000).",
    "category": "layout",
    "aliases": "overview inner gap, grid gap, overview spacing",
    "min": 0,
    "max": 1000
  },
  {
    "key": "overview_gap_outer",
    "kind": "int",
    "default": "30",
    "label": "Overview Outer Gap",
    "description": "Gap around the overview layout (0-1000).",
    "category": "layout",
    "aliases": "overview outer gap, grid margin, overview margin",
    "min": 0,
    "max": 1000
  },
  {
    "key": "overcircle_center_ratio",
    "kind": "float",
    "default": "0.5",
    "label": "Overcircle Center Ratio",
    "description": "Focused window width as a fraction of usable screen width (0.1-0.9).",
    "category": "layout",
    "aliases": "",
    "min": 0.1,
    "max": 0.9
  },
  {
    "key": "jump_labels",
    "kind": "string",
    "default": "HJKLASDFGQWERTYUIOPZXCVBNM",
    "label": "Jump Label Characters",
    "description": "Characters used to label windows in jump label mode, in order.",
    "category": "appearance",
    "aliases": "character set, letters, hint keys, selection keys"
  },
  {
    "key": "cursor_hide_timeout",
    "kind": "int",
    "default": "0",
    "label": "Cursor Hide Timeout",
    "description": "Seconds of inactivity before auto-hiding the cursor (0 = never).",
    "category": "behaviour",
    "aliases": "hide cursor, cursor auto-hide, cursor timeout",
    "min": 0,
    "max": 36000
  },
  {
    "key": "cursor_hide_on_keypress",
    "kind": "bool",
    "default": "0",
    "label": "Hide Cursor on Keypress",
    "description": "Auto-hide the cursor whenever any keyboard key is pressed.",
    "category": "behaviour",
    "aliases": "keypress hide, hide on keypress, typing hide"
  },
  {
    "key": "axis_bind_apply_timeout",
    "kind": "int",
    "default": "100",
    "label": "Axis Bind Apply Timeout",
    "description": "Minimum milliseconds between axis binding calls (0-1000). Closer scroll events are ignored.",
    "category": "input",
    "aliases": "scroll bind, axis bind, scroll timeout",
    "min": 0,
    "max": 1000
  },
  {
    "key": "focus_on_activate",
    "kind": "bool",
    "default": "1",
    "label": "Focus on Activate",
    "description": "Focus windows immediately when they request activation.",
    "category": "behaviour",
    "aliases": "urgency focus, activate, demand attention"
  },
  {
    "key": "numlock_on",
    "kind": "bool",
    "default": "0",
    "label": "NumLock on Startup",
    "description": "Turn on NumLock at startup.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "idle_inhibit_ignore_visible",
    "kind": "bool",
    "default": "0",
    "label": "Allow Hidden Clients to Inhibit Idle",
    "description": "Let clients that are not visible inhibit idle.",
    "category": "behaviour",
    "aliases": "inhibit, idle, dpms, screen blank, power save"
  },
  {
    "key": "idle_inhibit_when_fullscreen",
    "kind": "bool",
    "default": "0",
    "label": "Inhibit Idle When Fullscreen",
    "description": "Keep idle inhibited while a fullscreen window is focused.",
    "category": "behaviour",
    "aliases": ""
  },
  {
    "key": "sloppy_focus",
    "kind": "bool",
    "default": "1",
    "label": "Sloppy Focus",
    "description": "Focus follows the mouse pointer.",
    "category": "behaviour",
    "aliases": "focus follows mouse, mouse focus"
  },
  {
    "key": "warp_cursor",
    "kind": "bool",
    "default": "1",
    "label": "Warp Cursor",
    "description": "Warp the pointer to the center of the focused window when focus changes by keybinding.",
    "category": "behaviour",
    "aliases": "cursor warp, jump cursor"
  },
  {
    "key": "drag_corner",
    "kind": "int",
    "default": "3",
    "label": "Resize Corner",
    "description": "Floating window resize corner: 0 top-left, 1 top-right, 2 bottom-left, 3 bottom-right, 4 nearest.",
    "category": "behaviour",
    "aliases": "resize handle, drag edge, corner resize",
    "min": 0,
    "max": 4
  },
  {
    "key": "drag_warp_cursor",
    "kind": "bool",
    "default": "1",
    "label": "Warp Cursor on Drag Resize",
    "description": "Warp the pointer to the chosen corner when a resize starts from the window body.",
    "category": "behaviour",
    "aliases": "cursor warp resize, drag warp"
  },
  {
    "key": "enable_border_resize",
    "kind": "bool",
    "default": "1",
    "label": "Enable Border Resize",
    "description": "Drag a window border with the left mouse button to resize. Tiled windows show only shared edges.",
    "category": "window",
    "aliases": ""
  },
  {
    "key": "border_resize_size",
    "kind": "int",
    "default": "10",
    "label": "Border Resize Hitbox",
    "description": "Thickness in pixels of the resize grab strip. 0 uses the border width.",
    "category": "window",
    "aliases": "",
    "min": 0,
    "max": 50
  },
  {
    "key": "smart_gaps",
    "kind": "bool",
    "default": "0",
    "label": "Smart Gaps",
    "description": "Disable gaps when only one tiling window is visible.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "monocle_tab_mode",
    "kind": "bool",
    "default": "1",
    "label": "Monocle Tab Mode",
    "description": "Merge stacked windows into tabs in monocle layout.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "monocle_right_button_close",
    "kind": "bool",
    "default": "0",
    "label": "Right Click to Close",
    "description": "Right click on the tab bar closes that window.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "deck_tab_mode",
    "kind": "bool",
    "default": "1",
    "label": "Deck Tab Mode",
    "description": "Merge the deck layout's stack windows into a tab.",
    "category": "layout",
    "aliases": ""
  },
  {
    "key": "repeat_rate",
    "kind": "int",
    "default": "25",
    "label": "Repeat Rate",
    "description": "Keyboard repeat rate in key presses per second.",
    "category": "input",
    "aliases": "",
    "min": 1,
    "max": 1000
  },
  {
    "key": "repeat_delay",
    "kind": "int",
    "default": "600",
    "label": "Repeat Delay",
    "description": "Delay before key repeat starts, in milliseconds.",
    "category": "input",
    "aliases": "",
    "min": 1,
    "max": 20000
  },
  {
    "key": "disable_trackpad",
    "kind": "bool",
    "default": "0",
    "label": "Disable Trackpad",
    "description": "Disable all trackpad devices.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "touch_enable",
    "kind": "bool",
    "default": "1",
    "label": "Enable Touch",
    "description": "Turn on touchscreen input.",
    "category": "input",
    "aliases": "touchscreen, enable touch"
  },
  {
    "key": "touch_enable_mouse_emulation",
    "kind": "bool",
    "default": "0",
    "label": "Touch Mouse Emulation",
    "description": "Emulate left-button clicks and drags on surfaces that do not accept touch.",
    "category": "input",
    "aliases": "touch mouse, emulate mouse, touch clicks"
  },
  {
    "key": "tap_to_click",
    "kind": "bool",
    "default": "1",
    "label": "Tap to Click",
    "description": "Tap the trackpad to click.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "tap_and_drag",
    "kind": "bool",
    "default": "1",
    "label": "Tap and Drag",
    "description": "Tap and hold to drag items.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "drag_lock",
    "kind": "bool",
    "default": "1",
    "label": "Drag Lock",
    "description": "Keep dragging after lifting the finger.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "mouse_natural_scrolling",
    "kind": "bool",
    "default": "0",
    "label": "Mouse Natural Scrolling",
    "description": "Invert mouse scroll direction.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "trackpad_natural_scrolling",
    "kind": "bool",
    "default": "0",
    "label": "Trackpad Natural Scrolling",
    "description": "Invert trackpad scroll direction.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "cursor_size",
    "kind": "int",
    "default": "24",
    "label": "Cursor Size",
    "description": "XCursor size in pixels.",
    "category": "appearance",
    "aliases": "pointer, scale, dimensions",
    "min": 4,
    "max": 512
  },
  {
    "key": "cursor_theme",
    "kind": "string",
    "default": "",
    "label": "Cursor Theme",
    "description": "XCursor theme name. Empty uses the system XCursor theme.",
    "category": "appearance",
    "aliases": "pointer, icon, style"
  },
  {
    "key": "group_bar_decorate_font_desc",
    "kind": "string",
    "default": "monospace Bold 13",
    "label": "Group Bar Font",
    "description": "Pango font description for the group bar.",
    "category": "appearance",
    "aliases": "typeface, text, family"
  },
  {
    "key": "group_bar_decorate_fg_color",
    "kind": "color",
    "default": "0xc0caf5ff",
    "label": "Group Bar Text Color",
    "description": "Text color of the group bar.",
    "category": "appearance",
    "aliases": "foreground, text color, front"
  },
  {
    "key": "group_bar_decorate_bg_color",
    "kind": "color",
    "default": "0x1d2021ff",
    "label": "Group Bar Background",
    "description": "Background color of the group bar.",
    "category": "appearance",
    "aliases": "back, behind"
  },
  {
    "key": "group_bar_decorate_focus_fg_color",
    "kind": "color",
    "default": "0x9ece6aff",
    "label": "Group Bar Focus Text Color",
    "description": "Text color of the focused group bar entry.",
    "category": "appearance",
    "aliases": "focus foreground, active text"
  },
  {
    "key": "group_bar_decorate_focus_bg_color",
    "kind": "color",
    "default": "0x3c3836ff",
    "label": "Group Bar Focus Background",
    "description": "Background color of the focused group bar entry.",
    "category": "appearance",
    "aliases": "focus back, active background"
  },
  {
    "key": "group_bar_decorate_border_color",
    "kind": "color",
    "default": "0x3b4261ff",
    "label": "Group Bar Border Color",
    "description": "Border color of the group bar.",
    "category": "appearance",
    "aliases": "stroke, edge"
  },
  {
    "key": "group_bar_decorate_border_width",
    "kind": "int",
    "default": "4",
    "label": "Group Bar Border Width",
    "description": "Border width of the group bar in pixels.",
    "category": "appearance",
    "aliases": "stroke width, thickness",
    "min": 0,
    "max": 100
  },
  {
    "key": "group_bar_decorate_corner_radius",
    "kind": "int",
    "default": "5",
    "label": "Group Bar Corner Radius",
    "description": "Corner radius of the group bar in pixels.",
    "category": "appearance",
    "aliases": "rounding, rounded, curves",
    "min": 0,
    "max": 100
  },
  {
    "key": "group_bar_decorate_padding_x",
    "kind": "int",
    "default": "0",
    "label": "Group Bar Horizontal Padding",
    "description": "Horizontal padding inside the group bar in pixels.",
    "category": "appearance",
    "aliases": "spacing, inner, left, right",
    "min": 0,
    "max": 100
  },
  {
    "key": "group_bar_decorate_padding_y",
    "kind": "int",
    "default": "0",
    "label": "Group Bar Vertical Padding",
    "description": "Vertical padding inside the group bar in pixels.",
    "category": "appearance",
    "aliases": "spacing, inner, top, bottom",
    "min": 0,
    "max": 100
  },
  {
    "key": "title_message_bar_decorate_font_desc",
    "kind": "string",
    "default": "monospace Bold 13",
    "label": "Title Bar Font",
    "description": "Pango font description for the title message bar.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "title_message_bar_decorate_fg_color",
    "kind": "color",
    "default": "0xc0caf5ff",
    "label": "Title Bar Text Color",
    "description": "Text color of the title message bar.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "title_message_bar_decorate_bg_color",
    "kind": "color",
    "default": "0x1d2021ff",
    "label": "Title Bar Background",
    "description": "Background color of the title message bar.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "title_message_bar_decorate_focus_fg_color",
    "kind": "color",
    "default": "0x9ece6aff",
    "label": "Title Bar Focus Text Color",
    "description": "Text color of the focused title message bar entry.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "title_message_bar_decorate_focus_bg_color",
    "kind": "color",
    "default": "0x3c3836ff",
    "label": "Title Bar Focus Background",
    "description": "Background color of the focused title message bar entry.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "title_message_bar_decorate_border_color",
    "kind": "color",
    "default": "0x3b4261ff",
    "label": "Title Bar Border Color",
    "description": "Border color of the title message bar.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "title_message_bar_decorate_border_width",
    "kind": "int",
    "default": "0",
    "label": "Title Bar Border Width",
    "description": "Border width of the title message bar in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 100
  },
  {
    "key": "title_message_bar_decorate_corner_radius",
    "kind": "int",
    "default": "15",
    "label": "Title Bar Corner Radius",
    "description": "Corner radius of the title message bar in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 100
  },
  {
    "key": "title_message_bar_decorate_padding_x",
    "kind": "int",
    "default": "0",
    "label": "Title Bar Horizontal Padding",
    "description": "Horizontal padding inside the title message bar in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 100
  },
  {
    "key": "title_message_bar_decorate_padding_y",
    "kind": "int",
    "default": "0",
    "label": "Title Bar Vertical Padding",
    "description": "Vertical padding inside the title message bar in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 100
  },
  {
    "key": "tab_bar_decorate_font_desc",
    "kind": "string",
    "default": "monospace Bold 13",
    "label": "Tab Bar Font",
    "description": "Pango font description for the tab bar.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "tab_bar_decorate_fg_color",
    "kind": "color",
    "default": "0xc0caf5ff",
    "label": "Tab Bar Text Color",
    "description": "Text color of the tab bar.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "tab_bar_decorate_bg_color",
    "kind": "color",
    "default": "0x1d2021ff",
    "label": "Tab Bar Background",
    "description": "Background color of the tab bar.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "tab_bar_decorate_focus_fg_color",
    "kind": "color",
    "default": "0x7aa2f7ff",
    "label": "Tab Bar Focus Text Color",
    "description": "Text color of the focused tab bar entry.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "tab_bar_decorate_focus_bg_color",
    "kind": "color",
    "default": "0x3c3836ff",
    "label": "Tab Bar Focus Background",
    "description": "Background color of the focused tab bar entry.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "tab_bar_decorate_border_color",
    "kind": "color",
    "default": "0x3b4261ff",
    "label": "Tab Bar Border Color",
    "description": "Border color of the tab bar.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "tab_bar_decorate_border_width",
    "kind": "int",
    "default": "4",
    "label": "Tab Bar Border Width",
    "description": "Border width of the tab bar in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 100
  },
  {
    "key": "tab_bar_decorate_corner_radius",
    "kind": "int",
    "default": "5",
    "label": "Tab Bar Corner Radius",
    "description": "Corner radius of the tab bar in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 100
  },
  {
    "key": "tab_bar_decorate_padding_x",
    "kind": "int",
    "default": "0",
    "label": "Tab Bar Horizontal Padding",
    "description": "Horizontal padding inside the tab bar in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 100
  },
  {
    "key": "tab_bar_decorate_padding_y",
    "kind": "int",
    "default": "0",
    "label": "Tab Bar Vertical Padding",
    "description": "Vertical padding inside the tab bar in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 100
  },
  {
    "key": "jump_label_decorate_font_desc",
    "kind": "string",
    "default": "monospace Bold 16",
    "label": "Jump Label Font",
    "description": "Pango font description for the jump label.",
    "category": "appearance",
    "aliases": "typeface, text, family"
  },
  {
    "key": "jump_label_decorate_fg_color",
    "kind": "color",
    "default": "0xc4939dff",
    "label": "Jump Label Text Color",
    "description": "Text color of the jump label.",
    "category": "appearance",
    "aliases": "foreground, text color, front"
  },
  {
    "key": "jump_label_decorate_bg_color",
    "kind": "color",
    "default": "0x323232ff",
    "label": "Jump Label Background",
    "description": "Background color of the jump label.",
    "category": "appearance",
    "aliases": "back, behind"
  },
  {
    "key": "jump_label_decorate_focus_fg_color",
    "kind": "color",
    "default": "0xeda6b4ff",
    "label": "Jump Label Focus Text Color",
    "description": "Text color of the focused jump label entry.",
    "category": "appearance",
    "aliases": "focus foreground, active text"
  },
  {
    "key": "jump_label_decorate_focus_bg_color",
    "kind": "color",
    "default": "0x4e453cff",
    "label": "Jump Label Focus Background",
    "description": "Background color of the focused jump label entry.",
    "category": "appearance",
    "aliases": "focus back, active background"
  },
  {
    "key": "jump_label_decorate_border_color",
    "kind": "color",
    "default": "0x8baa9bff",
    "label": "Jump Label Border Color",
    "description": "Border color of the jump label.",
    "category": "appearance",
    "aliases": "stroke, edge"
  },
  {
    "key": "jump_label_decorate_border_width",
    "kind": "int",
    "default": "4",
    "label": "Jump Label Border Width",
    "description": "Border width of the jump label in pixels.",
    "category": "appearance",
    "aliases": "stroke width, thickness",
    "min": 0,
    "max": 100
  },
  {
    "key": "jump_label_decorate_corner_radius",
    "kind": "int",
    "default": "5",
    "label": "Jump Label Corner Radius",
    "description": "Corner radius of the jump label in pixels.",
    "category": "appearance",
    "aliases": "rounding, rounded, curves",
    "min": 0,
    "max": 100
  },
  {
    "key": "jump_label_decorate_padding_x",
    "kind": "int",
    "default": "10",
    "label": "Jump Label Horizontal Padding",
    "description": "Horizontal padding inside the jump label in pixels.",
    "category": "appearance",
    "aliases": "spacing, inner, left, right",
    "min": 0,
    "max": 100
  },
  {
    "key": "jump_label_decorate_padding_y",
    "kind": "int",
    "default": "10",
    "label": "Jump Label Vertical Padding",
    "description": "Vertical padding inside the jump label in pixels.",
    "category": "appearance",
    "aliases": "spacing, inner, top, bottom",
    "min": 0,
    "max": 100
  },
  {
    "key": "mouse_accel_profile",
    "kind": "enum",
    "default": "2",
    "label": "Mouse Acceleration Profile",
    "description": "Mouse acceleration profile: 0 none, 1 flat, 2 adaptive.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "mouse_accel_speed",
    "kind": "float",
    "default": "0",
    "label": "Mouse Acceleration Speed",
    "description": "Mouse acceleration speed from -1.0 to 1.0.",
    "category": "input",
    "aliases": "",
    "min": -1,
    "max": 1
  },
  {
    "key": "trackpad_accel_profile",
    "kind": "enum",
    "default": "2",
    "label": "Trackpad Acceleration Profile",
    "description": "Trackpad acceleration profile: 0 none, 1 flat, 2 adaptive.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "trackpad_accel_speed",
    "kind": "float",
    "default": "0",
    "label": "Trackpad Acceleration Speed",
    "description": "Trackpad acceleration speed from -1.0 to 1.0.",
    "category": "input",
    "aliases": "",
    "min": -1,
    "max": 1
  },
  {
    "key": "mouse_left_handed",
    "kind": "bool",
    "default": "0",
    "label": "Mouse Left Handed",
    "description": "Swap left and right mouse buttons.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "mouse_middle_button_emulation",
    "kind": "bool",
    "default": "0",
    "label": "Mouse Middle Button Emulation",
    "description": "Emit a middle click when both buttons are pressed together.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "mouse_scroll_method",
    "kind": "enum",
    "default": "1",
    "label": "Mouse Scroll Method",
    "description": "Scroll method: 0 disabled, 1 two-finger, 2 edge, 4 button.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2",
      "4"
    ]
  },
  {
    "key": "mouse_scroll_button",
    "kind": "int",
    "default": "274",
    "label": "Mouse Scroll Button",
    "description": "Button used for button scrolling on the mouse (272-279).",
    "category": "input",
    "aliases": "",
    "min": 272,
    "max": 279
  },
  {
    "key": "mouse_click_method",
    "kind": "enum",
    "default": "1",
    "label": "Mouse Click Method",
    "description": "Click method: 0 no emulation, 1 button areas, 2 clickfinger.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "mouse_send_events_mode",
    "kind": "enum",
    "default": "0",
    "label": "Mouse Send Events Mode",
    "description": "Send events: 0 enabled, 1 disabled, 2 disabled with an external pointer.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "trackpad_left_handed",
    "kind": "bool",
    "default": "0",
    "label": "Trackpad Left Handed",
    "description": "Swap left and right trackpad buttons.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "trackpad_middle_button_emulation",
    "kind": "bool",
    "default": "0",
    "label": "Trackpad Middle Button Emulation",
    "description": "Emit a middle click when both buttons are pressed together.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "trackpad_disable_while_typing",
    "kind": "bool",
    "default": "1",
    "label": "Disable While Typing",
    "description": "Temporarily disable the trackpad while typing.",
    "category": "input",
    "aliases": ""
  },
  {
    "key": "trackpad_scroll_method",
    "kind": "enum",
    "default": "1",
    "label": "Trackpad Scroll Method",
    "description": "Scroll method: 0 disabled, 1 two-finger, 2 edge, 4 button.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2",
      "4"
    ]
  },
  {
    "key": "trackpad_scroll_button",
    "kind": "int",
    "default": "274",
    "label": "Trackpad Scroll Button",
    "description": "Button used for button scrolling on the trackpad (272-279).",
    "category": "input",
    "aliases": "",
    "min": 272,
    "max": 279
  },
  {
    "key": "trackpad_click_method",
    "kind": "enum",
    "default": "1",
    "label": "Trackpad Click Method",
    "description": "Click method: 0 no emulation, 1 button areas, 2 clickfinger.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "trackpad_send_events_mode",
    "kind": "enum",
    "default": "0",
    "label": "Trackpad Send Events Mode",
    "description": "Send events: 0 enabled, 1 disabled, 2 disabled with an external pointer.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "send_events_mode",
    "kind": "enum",
    "default": "0",
    "label": "Send Events Mode",
    "description": "Touch and tablet events: 0 enabled, 1 disabled, 2 disabled with an external pointer.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1",
      "2"
    ]
  },
  {
    "key": "button_map",
    "kind": "enum",
    "default": "0",
    "label": "Button Map",
    "description": "Trackpad tap-to-button mapping: 0 left/right/middle, 1 left/middle/right.",
    "category": "input",
    "aliases": "",
    "options": [
      "0",
      "1"
    ]
  },
  {
    "key": "axis_scroll_factor",
    "kind": "float",
    "default": "1",
    "label": "Axis Scroll Factor",
    "description": "Multiplier for axis (wheel) scroll speed (0.1-10.0).",
    "category": "input",
    "aliases": "",
    "min": 0.1,
    "max": 10
  },
  {
    "key": "trackpad_scroll_factor",
    "kind": "float",
    "default": "1",
    "label": "Trackpad Scroll Factor",
    "description": "Multiplier for trackpad scroll speed (0.1-10.0).",
    "category": "input",
    "aliases": "",
    "min": 0.1,
    "max": 10
  },
  {
    "key": "gap_inner_horizontal",
    "kind": "int",
    "default": "5",
    "label": "Inner Gap Horizontal",
    "description": "Horizontal gap between tiled windows.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "gap_inner_vertical",
    "kind": "int",
    "default": "5",
    "label": "Inner Gap Vertical",
    "description": "Vertical gap between tiled windows.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "gap_outer_horizontal",
    "kind": "int",
    "default": "10",
    "label": "Outer Gap Horizontal",
    "description": "Horizontal gap between windows and screen edges.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "gap_outer_vertical",
    "kind": "int",
    "default": "10",
    "label": "Outer Gap Vertical",
    "description": "Vertical gap between windows and screen edges.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "scratchpad_width_ratio",
    "kind": "float",
    "default": "0.8",
    "label": "Scratchpad Width Ratio",
    "description": "Scratchpad width as a fraction of the monitor (0-1), used when the rule does not set a width. A value of 0 keeps the application's requested width.",
    "category": "scratchpad",
    "aliases": "scratchpad width, scratchpad size",
    "min": 0,
    "max": 1
  },
  {
    "key": "scratchpad_height_ratio",
    "kind": "float",
    "default": "0.9",
    "label": "Scratchpad Height Ratio",
    "description": "Scratchpad height as a fraction of the monitor (0-1), used when the rule does not set a height. A value of 0 keeps the application's requested height.",
    "category": "scratchpad",
    "aliases": "scratchpad height, scratchpad size",
    "min": 0,
    "max": 1
  },
  {
    "key": "special_dim",
    "kind": "float",
    "default": "0.5",
    "label": "Special Tag Dim",
    "description": "Background dim level while the special tag is active.",
    "category": "tag",
    "aliases": "",
    "min": 0,
    "max": 1
  },
  {
    "key": "special_gap_inner_horizontal",
    "kind": "int",
    "default": "10",
    "label": "Special Inner Gap Horizontal",
    "description": "Horizontal inner gap for windows on the special tag.",
    "category": "tag",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "special_gap_inner_vertical",
    "kind": "int",
    "default": "10",
    "label": "Special Inner Gap Vertical",
    "description": "Vertical inner gap for windows on the special tag.",
    "category": "tag",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "special_gap_outer_horizontal",
    "kind": "int",
    "default": "20",
    "label": "Special Outer Gap Horizontal",
    "description": "Horizontal outer gap for windows on the special tag.",
    "category": "tag",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "special_gap_outer_vertical",
    "kind": "int",
    "default": "20",
    "label": "Special Outer Gap Vertical",
    "description": "Vertical outer gap for windows on the special tag.",
    "category": "tag",
    "aliases": "",
    "min": 0,
    "max": 1000
  },
  {
    "key": "border_px",
    "kind": "int",
    "default": "4",
    "label": "Border Width",
    "description": "Thickness of window borders in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 200
  },
  {
    "key": "group_bar_height",
    "kind": "int",
    "default": "33",
    "label": "Group Bar Height",
    "description": "Height of the per-window group bar in pixels.",
    "category": "appearance",
    "aliases": "size, thickness",
    "min": 0,
    "max": 500
  },
  {
    "key": "tab_bar_height",
    "kind": "int",
    "default": "33",
    "label": "Tab Bar Height",
    "description": "Height of the tab bar in pixels.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 500
  },
  {
    "key": "title_message_bar_height",
    "kind": "int",
    "default": "52",
    "label": "Title Message Bar Height",
    "description": "Height of the title message bar in overcircle and the switcher. 0 hides it.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 500
  },
  {
    "key": "title_message_bar_gap",
    "kind": "int",
    "default": "20",
    "label": "Title Message Bar Gap",
    "description": "Gap between the title message bar and the focused overview card or switcher panel.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 500
  },
  {
    "key": "always_show_group_bar",
    "kind": "bool",
    "default": "0",
    "label": "Always Show Group Bar",
    "description": "Show the group bar on every window.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "group_bar_close_button_enable",
    "kind": "bool",
    "default": "0",
    "label": "Group Bar Close Button",
    "description": "Show a close button on the group bar.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "group_bar_button_size",
    "kind": "int",
    "default": "16",
    "label": "Close Button Size",
    "description": "Close button size in px.",
    "category": "appearance",
    "aliases": "",
    "min": 4,
    "max": 64
  },
  {
    "key": "group_bar_button_margin",
    "kind": "int",
    "default": "4",
    "label": "Close Button Margin",
    "description": "Close button inset from the right edge in px.",
    "category": "appearance",
    "aliases": "",
    "min": 0,
    "max": 50
  },
  {
    "key": "group_bar_button_color",
    "kind": "color",
    "default": "0xad401fff",
    "label": "Close Button Color",
    "description": "Close button color.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "root_color",
    "kind": "color",
    "default": "0x323232ff",
    "label": "Root Background",
    "description": "Desktop background behind all windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "shadows_color",
    "kind": "color",
    "default": "0x000000ff",
    "label": "Shadow Color",
    "description": "Drop shadow color for windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "dim_enable",
    "kind": "bool",
    "default": "0",
    "label": "Dim Enable",
    "description": "Enable the dim overlay on windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "dim_focused_color",
    "kind": "color",
    "default": "0x00000000",
    "label": "Dim Focused Color",
    "description": "Dim color of the focused window.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "dim_unfocused_color",
    "kind": "color",
    "default": "0x00000055",
    "label": "Dim Unfocused Color",
    "description": "Dim color for unfocused windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "border_color",
    "kind": "color",
    "default": "0x444444ff",
    "label": "Inactive Border Color",
    "description": "Border color for unfocused windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "drop_color",
    "kind": "color",
    "default": "0xd5899d80",
    "label": "Drop Target Color",
    "description": "Color of the drop target rectangle shown while dragging a tiled window.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "split_color",
    "kind": "color",
    "default": "0xeb441eff",
    "label": "Split Indicator",
    "description": "Color of the dwindle manual split guide line.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "focus_color",
    "kind": "color",
    "default": "0xc66b25ff",
    "label": "Active Border Color",
    "description": "Border color of the focused window on the selected monitor.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "maximized_screen_color",
    "kind": "color",
    "default": "0x89aa61ff",
    "label": "Maximized Border",
    "description": "Border color for a focused maximized window.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "urgent_color",
    "kind": "color",
    "default": "0xad401fff",
    "label": "Urgent Border Color",
    "description": "Border color for urgent windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "scratchpad_color",
    "kind": "color",
    "default": "0x516c93ff",
    "label": "Scratchpad Border Color",
    "description": "Border color for a focused scratchpad window.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "global_color",
    "kind": "color",
    "default": "0xb153a7ff",
    "label": "Global Border Color",
    "description": "Border color for a focused global window.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "overlay_color",
    "kind": "color",
    "default": "0x14a57cff",
    "label": "Overlay Color",
    "description": "Border color for overlay windows.",
    "category": "appearance",
    "aliases": ""
  },
  {
    "key": "animation_duration_overview",
    "kind": "int",
    "default": "300",
    "label": "Overview Animation Duration",
    "description": "Overview enter and exit animation duration (ms). mango >= 0.19 only.",
    "category": "animation",
    "aliases": "overview duration, overview ms",
    "min": 0,
    "max": 50000
  },
  {
    "key": "cursor_open_warp",
    "kind": "bool",
    "default": "0",
    "label": "Cursor Open Warp",
    "description": "Warp cursor when opening a window. mango >= 0.19 only.",
    "category": "behaviour",
    "aliases": "warp on open"
  },
  {
    "key": "workspace_overview_border_width",
    "kind": "int",
    "default": "2",
    "label": "Workspace Overview Border Width",
    "description": "Border width in the workspace overview grid. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "overview border",
    "min": 0,
    "max": 100
  },
  {
    "key": "workspace_overview_gap",
    "kind": "int",
    "default": "5",
    "label": "Workspace Overview Gap",
    "description": "Gap between windows in the workspace overview grid. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "overview grid gap",
    "min": 0,
    "max": 1000
  },
  {
    "key": "workspace_overview_occupied_keep_seen_tags",
    "kind": "bool",
    "default": "1",
    "label": "Workspace Overview Keep Seen Tags",
    "description": "Keep already-seen (occupied) tags visible in the workspace overview. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "overview occupied tags"
  },
  {
    "key": "workspace_overview_scroll_direction",
    "kind": "enum",
    "default": "vertical",
    "label": "Workspace Overview Scroll Direction",
    "description": "Scrolling direction in the workspace overview. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "overview scroll",
    "options": [
      "vertical",
      "horizontal"
    ]
  },
  {
    "key": "animation_curve_overview",
    "kind": "curve",
    "default": "0.46,1,0.29,0.99",
    "label": "Overview Animation Curve",
    "description": "Bezier curve for overview animation (cubic-bezier x1,y1,x2,y2). mango >= 0.19 only.",
    "category": "animation",
    "aliases": "overview curve"
  },
  {
    "key": "animation_duration_workspace_overview_open",
    "kind": "int",
    "default": "260",
    "label": "Workspace Overview Open Duration",
    "description": "Workspace overview open animation duration (ms). mango >= 0.19 only.",
    "category": "animation",
    "aliases": "wsov open duration",
    "min": 1,
    "max": 50000
  },
  {
    "key": "animation_duration_workspace_overview_close",
    "kind": "int",
    "default": "260",
    "label": "Workspace Overview Close Duration",
    "description": "Workspace overview close animation duration (ms). mango >= 0.19 only.",
    "category": "animation",
    "aliases": "wsov close duration",
    "min": 1,
    "max": 50000
  },
  {
    "key": "animation_duration_workspace_overview_move",
    "kind": "int",
    "default": "382",
    "label": "Workspace Overview Move Duration",
    "description": "Workspace overview move animation duration (ms). mango >= 0.19 only.",
    "category": "animation",
    "aliases": "wsov move duration",
    "min": 1,
    "max": 50000
  },
  {
    "key": "workspace_overview_drag_threshold",
    "kind": "int",
    "default": "5",
    "label": "Workspace Overview Drag Threshold",
    "description": "Drag distance (px) before a workspace overview drag starts. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "wsov drag threshold",
    "min": 0,
    "max": 1000
  },
  {
    "key": "workspace_overview_scroll_ratio",
    "kind": "float",
    "default": "0.8",
    "label": "Workspace Overview Scroll Ratio",
    "description": "Workspace overview scroll ratio. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "wsov scroll ratio",
    "min": 0.1,
    "max": 1
  },
  {
    "key": "workspace_overview_drag_scroll_speed",
    "kind": "float",
    "default": "1.5",
    "label": "Workspace Overview Drag Scroll Speed",
    "description": "Workspace overview edge drag-scroll speed. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "wsov drag scroll speed",
    "min": 0.1,
    "max": 10
  },
  {
    "key": "workspace_overview_scroll_decel_start_interval",
    "kind": "int",
    "default": "50",
    "label": "Workspace Overview Scroll Decel Start Interval",
    "description": "Workspace overview scroll deceleration start interval (ms). mango >= 0.19 only.",
    "category": "layout",
    "aliases": "wsov decel interval",
    "min": 1,
    "max": 1000
  },
  {
    "key": "workspace_overview_scroll_decel_gain",
    "kind": "float",
    "default": "0.5",
    "label": "Workspace Overview Scroll Decel Gain",
    "description": "Workspace overview scroll deceleration gain. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "wsov decel gain",
    "min": 0,
    "max": 1
  },
  {
    "key": "workspace_overview_focused_dim_opacity",
    "kind": "float",
    "default": "0",
    "label": "Workspace Overview Focused Dim Opacity",
    "description": "Dim opacity for the focused window in the workspace overview. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "wsov focused dim",
    "min": 0,
    "max": 1
  },
  {
    "key": "workspace_overview_unfocused_dim_opacity",
    "kind": "float",
    "default": "0.2",
    "label": "Workspace Overview Unfocused Dim Opacity",
    "description": "Dim opacity for unfocused windows in the workspace overview. mango >= 0.19 only.",
    "category": "layout",
    "aliases": "wsov unfocused dim",
    "min": 0,
    "max": 1
  },
  {
    "key": "animation_curve_workspace_overview_open",
    "kind": "curve",
    "default": "0.33,1,0.67,1",
    "label": "Workspace Overview Open Curve",
    "description": "Bezier curve for workspace overview open animation (cubic-bezier x1,y1,x2,y2). mango >= 0.19 only.",
    "category": "animation",
    "aliases": "wsov open curve"
  },
  {
    "key": "animation_curve_workspace_overview_close",
    "kind": "curve",
    "default": "0.33,1,0.67,1",
    "label": "Workspace Overview Close Curve",
    "description": "Bezier curve for workspace overview close animation (cubic-bezier x1,y1,x2,y2). mango >= 0.19 only.",
    "category": "animation",
    "aliases": "wsov close curve"
  },
  {
    "key": "animation_curve_workspace_overview_move",
    "kind": "curve",
    "default": "0.26,0.99,0.26,1",
    "label": "Workspace Overview Move Curve",
    "description": "Bezier curve for workspace overview move animation (cubic-bezier x1,y1,x2,y2). mango >= 0.19 only.",
    "category": "animation",
    "aliases": "wsov move curve"
  }
];
