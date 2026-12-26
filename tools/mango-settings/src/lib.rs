//! Reusable core for MangoWM settings editing.
//! Dep-free (std only). Keeps config text round-trippable: only the
//! edited key line is rewritten, comments/binds/source lines preserved.

pub mod catalog;

pub use catalog::{Kind, Opt, CATEGORY_LABELS, CATEGORY_ORDER, LAYOUTS, OPTIONS, MANGO_VERSION};

use std::io;
use std::path::{Path, PathBuf};

#[derive(Clone, Debug, PartialEq)]
pub enum Line {
    Raw(String),
    Entry {
        key: String,
        value: String,
        trailing: String,
        /// Original source line (kept for untouched entries to avoid formatting drift).
        original: String,
    },
}

/// Split a config line into (body, trailing-comment) the way mangowm's
/// remove_comment() does: a `#` preceded by whitespace outside quotes
/// starts the comment.
pub fn split_comment(line: &str) -> (&str, &str) {
    let bytes = line.as_bytes();
    let mut quote: Option<u8> = None;
    for i in 0..bytes.len() {
        let b = bytes[i];
        match quote {
            None => {
                if b == b'\'' || b == b'"' {
                    quote = Some(b);
                } else if b == b'#' && i > 0 && (bytes[i - 1] as char).is_whitespace() {
                    return (line[..i].trim_end(), &line[i..]);
                }
            }
            Some(q) => {
                if b == q {
                    quote = None;
                }
            }
        }
    }
    (line, "")
}

pub fn parse_lines(text: &str) -> Vec<Line> {
    text.lines()
        .map(|raw| {
            let trimmed = raw.trim();
            if trimmed.is_empty() || trimmed.starts_with('#') {
                return Line::Raw(raw.to_string());
            }
            let (body, comment) = split_comment(raw);
            match body.split_once('=') {
                Some((k, v)) if !k.trim().is_empty() => Line::Entry {
                    key: k.trim().to_string(),
                    value: v.trim().to_string(),
                    trailing: if comment.is_empty() {
                        String::new()
                    } else {
                        format!(" {}", comment)
                    },
                    original: raw.to_string(),
                },
                _ => Line::Raw(raw.to_string()),
            }
        })
        .collect()
}

pub fn render_lines(lines: &[Line]) -> String {
    let mut out = String::new();
    for line in lines {
        match line {
            Line::Raw(s) => {
                out.push_str(s);
                out.push('\n');
            }
            Line::Entry {
                key,
                value,
                trailing,
                original,
            } => {
                if !original.is_empty() {
                    out.push_str(original);
                    out.push('\n');
                } else {
                    out.push_str(&format!("{}={}{}\n", key, value, trailing));
                }
            }
        }
    }
    out
}

pub fn load(path: &Path) -> Vec<Line> {
    match std::fs::read_to_string(path) {
        Ok(text) => parse_lines(&text),
        Err(e) if e.kind() == io::ErrorKind::NotFound => Vec::new(),
        Err(_) => Vec::new(), // legacy best-effort; prefer load_config_checked
    }
}

pub fn load_checked(path: &Path) -> io::Result<Vec<Line>> {
    match std::fs::read_to_string(path) {
        Ok(text) => Ok(parse_lines(&text)),
        Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(Vec::new()),
        Err(e) => Err(e),
    }
}

pub fn save(path: &Path, lines: &[Line]) -> io::Result<()> {
    if let Some(parent) = path.parent() {
        if !parent.as_os_str().is_empty() {
            std::fs::create_dir_all(parent)?;
        }
    }
    let content = render_lines(lines);
    let tmp = path.with_extension("tmp.mango-settings");
    std::fs::write(&tmp, content)?;
    std::fs::rename(&tmp, path)
}

pub fn default_config_path() -> PathBuf {
    if let Ok(x) = std::env::var("XDG_CONFIG_HOME") {
        if !x.is_empty() {
            return PathBuf::from(x).join("mango/config.conf");
        }
    }
    let home = std::env::var("HOME").unwrap_or_else(|_| ".".to_string());
    PathBuf::from(home).join(".config/mango/config.conf")
}

pub fn find_opt(key: &str) -> Option<&'static Opt> {
    OPTIONS.iter().find(|o| o.key == key)
}

pub fn effective<'a>(lines: &'a [Line], opt: &Opt) -> &'a str {
    for line in lines.iter().rev() {
        if let Line::Entry { key, value, .. } = line {
            if key == opt.key {
                return value;
            }
        }
    }
    opt.default
}

pub fn set_value(lines: &mut Vec<Line>, opt: &Opt, value: &str) {
    // Replace the last occurrence, drop earlier duplicates (last wins
    // in mangowm, so this preserves semantics).
    let mut seen_last = false;
    let mut new_lines: Vec<Line> = Vec::with_capacity(lines.len());
    for line in lines.iter().rev() {
        match line {
            Line::Entry { key, trailing, .. } if key == opt.key => {
                if !seen_last {
                    new_lines.push(Line::Entry {
                        key: opt.key.to_string(),
                        value: value.to_string(),
                        trailing: trailing.clone(),
                        original: String::new(), // mutated: render normalized
                    });
                    seen_last = true;
                }
                // earlier duplicates dropped
            }
            other => new_lines.push(other.clone()),
        }
    }
    new_lines.reverse();
    if !seen_last {
        new_lines.push(Line::Entry {
            key: opt.key.to_string(),
            value: value.to_string(),
            trailing: String::new(),
            original: String::new(),
        });
    }
    *lines = new_lines;
}

pub fn reset_value(lines: &mut Vec<Line>, key: &str) {
    lines.retain(|l| !matches!(l, Line::Entry { key: k, .. } if k == key));
}

pub fn validate(opt: &Opt, input: &str) -> Result<String, String> {
    let v = input.trim();
    match opt.kind {
        Kind::Bool => match v.to_ascii_lowercase().as_str() {
            "1" | "true" | "on" | "yes" => Ok("1".to_string()),
            "0" | "false" | "off" | "no" => Ok("0".to_string()),
            _ => Err(format!("expected bool (1/0/true/false), got {v:?}")),
        },
        Kind::Int => {
            let n: i64 = v
                .parse()
                .map_err(|_| format!("expected integer, got {v:?}"))?;
            check_range(opt, n as f64)?;
            Ok(n.to_string())
        }
        Kind::Float => {
            let n: f64 = v
                .parse()
                .map_err(|_| format!("expected number, got {v:?}"))?;
            if !n.is_finite() {
                return Err(format!("expected finite number, got {v:?}"));
            }
            check_range(opt, n)?;
            Ok(v.to_string())
        }
        Kind::Enum => {
            if opt.options.contains(&v) {
                Ok(v.to_string())
            } else {
                Err(format!(
                    "expected one of [{}], got {v:?}",
                    opt.options.join(", ")
                ))
            }
        }
        Kind::Color => {
            let hex = v
                .strip_prefix("0x")
                .or_else(|| v.strip_prefix('#'))
                .unwrap_or(v);
            let ok = (hex.len() == 6 || hex.len() == 8) && hex.chars().all(|c| c.is_ascii_hexdigit());
            if ok {
                Ok(v.to_string())
            } else {
                Err(format!("expected color like 0xRRGGBBAA, got {v:?}"))
            }
        }
        Kind::Curve | Kind::Preset => {
            let nums: Vec<&str> = v.split(',').map(|s| s.trim()).collect();
            let min_count = if opt.kind == Kind::Curve { 4 } else { 2 };
            let max_count = if opt.kind == Kind::Curve { 4 } else { 16 };
            if nums.len() < min_count || nums.len() > max_count {
                return Err(format!(
                    "expected {} comma-separated numbers, got {}",
                    if min_count == max_count {
                        min_count.to_string()
                    } else {
                        format!("{min_count}-{max_count}")
                    },
                    nums.len()
                ));
            }
            for n in &nums {
                let parsed: f64 = n
                    .parse()
                    .map_err(|_| format!("expected comma-separated numbers, got {v:?}"))?;
                if !parsed.is_finite() {
                    return Err(format!("expected finite numbers, got {v:?}"));
                }
            }
            Ok(v.to_string())
        }
        Kind::LayoutArray => {
            if v.is_empty() {
                return Ok(String::new());
            }
            for name in v.split(',') {
                let name = name.trim();
                if !LAYOUTS.contains(&name) {
                    return Err(format!(
                        "unknown layout {name:?}; expected subset of [{}]",
                        LAYOUTS.join(", ")
                    ));
                }
            }
            Ok(v.to_string())
        }
        Kind::Str => {
            if v.contains('\n') {
                return Err("value must be a single line".to_string());
            }
            // A '#' would be parsed as a trailing comment on round-trip.
            if v.contains('#') {
                return Err("value must not contain '#' (would be parsed as a comment)".to_string());
            }
            Ok(v.to_string())
        }
    }
}

pub fn check_range(opt: &Opt, n: f64) -> Result<(), String> {
    if let Some(min) = opt.min {
        if n < min {
            return Err(format!("{} is below minimum {}", n, min));
        }
    }
    if let Some(max) = opt.max {
        if n > max {
            return Err(format!("{} is above maximum {}", n, max));
        }
    }
    Ok(())
}

pub fn values_differ(a: &str, b: &str) -> bool {
    if a == b {
        return false;
    }
    if let (Ok(x), Ok(y)) = (a.parse::<f64>(), b.parse::<f64>()) {
        return x != y;
    }
    true
}

// ---- config tree (source/source_optional) ----

#[derive(Clone, Debug)]
pub struct ConfigFile {
    pub path: PathBuf,
    pub lines: Vec<Line>,
}

#[derive(Clone, Debug)]
pub struct Config {
    pub root: PathBuf,
    pub files: Vec<ConfigFile>, // unique files (for saving)
    /// Evaluation segments in actual source order: (file_idx, line_start, line_end_exclusive).
    /// A file may appear multiple times when sources are interleaved.
    pub eval: Vec<(usize, usize, usize)>,
}

fn expand_tilde(p: &str) -> PathBuf {
    if p == "~" {
        if let Ok(home) = std::env::var("HOME") {
            return PathBuf::from(home);
        }
    }
    if let Some(rest) = p.strip_prefix("~/") {
        if let Ok(home) = std::env::var("HOME") {
            return PathBuf::from(home).join(rest);
        }
    }
    PathBuf::from(p)
}

pub fn resolve_source_path(base_file: &Path, value: &str) -> PathBuf {
    let expanded = expand_tilde(value.trim());
    if expanded.is_absolute() {
        expanded
    } else {
        base_file
            .parent()
            .unwrap_or_else(|| Path::new("."))
            .join(expanded)
    }
}

fn canonical_or_same(p: &Path) -> PathBuf {
    std::fs::canonicalize(p).unwrap_or_else(|_| p.to_path_buf())
}

fn get_or_insert_file(
    files: &mut Vec<ConfigFile>,
    file_index: &mut std::collections::HashMap<PathBuf, usize>,
    path: &Path,
    lines: Vec<Line>,
) -> usize {
    let canon = canonical_or_same(path);
    if let Some(&idx) = file_index.get(&canon) {
        return idx;
    }
    let idx = files.len();
    files.push(ConfigFile { path: path.to_path_buf(), lines });
    file_index.insert(canon, idx);
    idx
}

fn load_tree_into(
    path: &Path,
    files: &mut Vec<ConfigFile>,
    file_index: &mut std::collections::HashMap<PathBuf, usize>,
    eval: &mut Vec<(usize, usize, usize)>,
    seen: &mut std::collections::HashSet<PathBuf>,
    optional: bool,
) -> io::Result<()> {
    let canon = canonical_or_same(path);
    if !seen.insert(canon.clone()) {
        return Ok(()); // cycle guard
    }
    let text = match std::fs::read_to_string(path) {
        Ok(t) => t,
        Err(e) => {
            let is_overrides = path
                .file_name()
                .and_then(|n| n.to_str())
                .map(|n| n.eq_ignore_ascii_case("Overrides.conf"))
                .unwrap_or(false);
            if e.kind() == io::ErrorKind::NotFound {
                // Missing optional: keep an empty Overrides.conf entry as write target.
                if !optional || is_overrides {
                    let idx = get_or_insert_file(files, file_index, path, Vec::new());
                    eval.push((idx, 0, 0));
                }
                return Ok(());
            }
            // Permission/other IO errors must surface (bug 15).
            if !optional {
                return Err(e);
            }
            // Optional source with IO error: surface too (not "missing").
            return Err(e);
        }
    };
    let lines = parse_lines(&text);
    let idx = get_or_insert_file(files, file_index, path, lines.clone());

    // Evaluate lines in order; when a source is encountered, the segment before it
    // is evaluated, then the sourced file, then the remainder of this file.
    let mut seg_start: usize = 0;
    for (i, line) in lines.iter().enumerate() {
        if let Line::Entry { key, value, .. } = line {
            if key == "source" || key == "source_optional" {
                // Include the source directive line itself in the current segment.
                let seg_end = i + 1;
                if seg_end > seg_start {
                    eval.push((idx, seg_start, seg_end));
                }
                seg_start = i + 1;
                let src_path = resolve_source_path(path, value);
                let is_opt = key == "source_optional";
                let src_canon = canonical_or_same(&src_path);
                if !seen.contains(&src_canon) {
                    load_tree_into(&src_path, files, file_index, eval, seen, is_opt)?;
                }
                continue;
            }
        }
    }
    if seg_start < lines.len() {
        eval.push((idx, seg_start, lines.len()));
    } else if lines.is_empty() {
        // keep an eval entry so owning/target logic sees the file
        eval.push((idx, 0, 0));
    }
    Ok(())
}

pub fn load_config(path: &Path) -> Config {
    load_config_checked(path).unwrap_or_else(|_| {
        let mut files = Vec::new();
        let mut file_index = std::collections::HashMap::new();
        let mut eval = Vec::new();
        let idx = get_or_insert_file(&mut files, &mut file_index, path, Vec::new());
        eval.push((idx, 0, 0));
        Config { root: path.to_path_buf(), files, eval }
    })
}

pub fn load_config_checked(path: &Path) -> io::Result<Config> {
    let mut files: Vec<ConfigFile> = Vec::new();
    let mut file_index = std::collections::HashMap::new();
    let mut eval: Vec<(usize, usize, usize)> = Vec::new();
    let mut seen = std::collections::HashSet::new();
    load_tree_into(path, &mut files, &mut file_index, &mut eval, &mut seen, false)?;
    if files.is_empty() {
        let idx = get_or_insert_file(&mut files, &mut file_index, path, Vec::new());
        eval.push((idx, 0, 0));
    }
    Ok(Config {
        root: path.to_path_buf(),
        files,
        eval,
    })
}

pub fn effective_in_config<'a>(config: &'a Config, opt: &Opt) -> &'a str {
    for &(fi, start, end) in config.eval.iter().rev() {
        if let Some(file) = config.files.get(fi) {
            let end = end.min(file.lines.len());
            let start = start.min(end);
            for line in file.lines[start..end].iter().rev() {
                if let Line::Entry { key, value, .. } = line {
                    if key == opt.key {
                        return value;
                    }
                }
            }
        }
    }
    opt.default
}

pub fn owning_file_index(config: &Config, key: &str) -> Option<usize> {
    for &(fi, start, end) in config.eval.iter().rev() {
        if let Some(file) = config.files.get(fi) {
            let end = end.min(file.lines.len());
            let start = start.min(end);
            if file.lines[start..end]
                .iter()
                .any(|l| matches!(l, Line::Entry { key: k, .. } if k == key))
            {
                return Some(fi);
            }
        }
    }
    None
}

pub fn write_target_index(config: &Config) -> usize {
    // Prefer Overrides.conf if present in tree (end4 convention: sourced last).
    if let Some((i, _)) = config.files.iter().enumerate().rev().find(|(_, f)| {
        f.path
            .file_name()
            .and_then(|n| n.to_str())
            .map(|n| n.eq_ignore_ascii_case("Overrides.conf"))
            .unwrap_or(false)
    }) {
        return i;
    }
    // else root (index 0)
    0
}

pub fn owner_or_target_index(config: &Config, key: &str) -> usize {
    owning_file_index(config, key).unwrap_or_else(|| write_target_index(config))
}

pub fn config_file_for_key<'a>(config: &'a Config, key: &str) -> &'a ConfigFile {
    &config.files[owner_or_target_index(config, key)]
}

pub fn write_target_path(config: &Config) -> &Path {
    &config.files[write_target_index(config)].path
}

pub fn set_in_config(config: &mut Config, opt: &Opt, value: &str) -> usize {
    let idx = owner_or_target_index(config, opt.key);
    set_value(&mut config.files[idx].lines, opt, value);
    idx
}

pub fn reset_in_config(config: &mut Config, opt: &Opt) -> Option<(usize, String)> {
    let idx = owning_file_index(config, opt.key)?;
    reset_value(&mut config.files[idx].lines, opt.key);
    // Effective may fall back to a lower layer; callers must live-apply this value.
    let eff = effective_in_config(config, opt).to_string();
    Some((idx, eff))
}

pub fn save_config_file(config: &Config, idx: usize) -> io::Result<()> {
    let f = &config.files[idx];
    save(&f.path, &f.lines)
}
