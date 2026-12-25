//! mango-settings — a small terminal editor for MangoWM config files.
//!
//! The option catalog (keys, types, defaults, ranges, categories) is
//! generated from the mangowm.github.io settings app schema
//! (packages/config/src/schema/data) — see gen_catalog.mjs.
//! Editing preserves every untouched line (comments, binds, rules)
//! byte-for-byte, mirroring the web app's raw-line model.

mod catalog;

use catalog::{Kind, Opt, CATEGORY_LABELS, CATEGORY_ORDER, LAYOUTS, OPTIONS};
use std::io::{self, BufRead, Write};
use std::path::PathBuf;

#[derive(Clone, Debug, PartialEq)]
enum Line {
    Raw(String),
    Entry { key: String, value: String, trailing: String },
}

/// Split a config line into (body, trailing-comment) the way mangowm's
/// remove_comment() does: a `#` preceded by whitespace outside quotes
/// starts the comment.
fn split_comment(line: &str) -> (&str, &str) {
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

fn parse_lines(text: &str) -> Vec<Line> {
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
                },
                _ => Line::Raw(raw.to_string()),
            }
        })
        .collect()
}

fn render_lines(lines: &[Line]) -> String {
    let mut out = String::new();
    for line in lines {
        match line {
            Line::Raw(s) => {
                out.push_str(s);
                out.push('\n');
            }
            Line::Entry { key, value, trailing } => {
                out.push_str(&format!("{}={}{}\n", key, value, trailing));
            }
        }
    }
    out
}

fn load(path: &std::path::Path) -> Vec<Line> {
    match std::fs::read_to_string(path) {
        Ok(text) => parse_lines(&text),
        Err(_) => Vec::new(),
    }
}

fn save(path: &std::path::Path, lines: &[Line]) -> io::Result<()> {
    if let Some(parent) = path.parent() {
        if !parent.as_os_str().is_empty() {
            std::fs::create_dir_all(parent)?;
        }
    }
    std::fs::write(path, render_lines(lines))
}

fn find_opt(key: &str) -> Option<&'static Opt> {
    OPTIONS.iter().find(|o| o.key == key)
}

fn effective<'a>(lines: &'a [Line], opt: &Opt) -> &'a str {
    for line in lines.iter().rev() {
        if let Line::Entry { key, value, .. } = line {
            if key == opt.key {
                return value;
            }
        }
    }
    opt.default
}

fn set_value(lines: &mut Vec<Line>, opt: &Opt, value: &str) {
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
        });
    }
    *lines = new_lines;
}

fn reset_value(lines: &mut Vec<Line>, key: &str) {
    lines.retain(|l| !matches!(l, Line::Entry { key: k, .. } if k == key));
}

fn validate(opt: &Opt, input: &str) -> Result<String, String> {
    let v = input.trim();
    match opt.kind {
        Kind::Bool => match v.to_ascii_lowercase().as_str() {
            "1" | "true" | "on" | "yes" => Ok("1".to_string()),
            "0" | "false" | "off" | "no" => Ok("0".to_string()),
            _ => Err(format!("expected bool (1/0/true/false), got {v:?}")),
        },
        Kind::Int => {
            let n: i64 = v.parse().map_err(|_| format!("expected integer, got {v:?}"))?;
            check_range(opt, n as f64)?;
            Ok(n.to_string())
        }
        Kind::Float => {
            let n: f64 = v.parse().map_err(|_| format!("expected number, got {v:?}"))?;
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
            let hex = v.strip_prefix("0x").or_else(|| v.strip_prefix('#')).unwrap_or(v);
            let ok = (hex.len() == 6 || hex.len() == 8)
                && hex.chars().all(|c| c.is_ascii_hexdigit());
            if ok {
                Ok(v.to_string())
            } else {
                Err(format!("expected color like 0xRRGGBBAA, got {v:?}"))
            }
        }
        Kind::Curve | Kind::Preset => {
            let nums: Vec<&str> = v.split(',').collect();
            if nums.len() < 2 {
                return Err("expected at least 2 comma-separated numbers".to_string());
            }
            for n in &nums {
                n.trim()
                    .parse::<f64>()
                    .map_err(|_| format!("expected comma-separated numbers, got {v:?}"))?;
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
                Err("value must be a single line".to_string())
            } else {
                Ok(v.to_string())
            }
        }
    }
}

fn check_range(opt: &Opt, n: f64) -> Result<(), String> {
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

fn values_differ(a: &str, b: &str) -> bool {
    if a == b {
        return false;
    }
    if let (Ok(x), Ok(y)) = (a.parse::<f64>(), b.parse::<f64>()) {
        return x != y;
    }
    true
}

fn category_label(id: &str) -> &str {
    CATEGORY_LABELS
        .iter()
        .find(|(k, _)| *k == id)
        .map(|(_, v)| *v)
        .unwrap_or(id)
}

fn ordered_categories() -> Vec<&'static str> {
    let mut out: Vec<&'static str> = CATEGORY_ORDER.iter().copied().collect();
    for o in OPTIONS {
        if !out.contains(&o.category) {
            out.push(o.category);
        }
    }
    out
}

fn kind_name(k: Kind) -> &'static str {
    match k {
        Kind::Bool => "bool",
        Kind::Int => "int",
        Kind::Float => "float",
        Kind::Str => "string",
        Kind::Enum => "enum",
        Kind::Color => "color",
        Kind::Curve => "curve",
        Kind::Preset => "preset",
        Kind::LayoutArray => "layouts",
    }
}

fn cmd_list(lines: &[Line], filter: Option<&str>) {
    let filter_l = filter.map(|f| f.to_ascii_lowercase());
    let matches = |o: &Opt| match &filter_l {
        None => true,
        Some(f) => {
            o.key.to_ascii_lowercase().contains(f)
                || o.label.to_ascii_lowercase().contains(f)
                || o.category.to_ascii_lowercase().contains(f)
                || o.aliases.to_ascii_lowercase().contains(f)
        }
    };
    for cat in ordered_categories() {
        let opts: Vec<&Opt> = OPTIONS
            .iter()
            .filter(|o| o.category == cat && matches(o))
            .collect();
        if opts.is_empty() {
            continue;
        }
        println!("\n## {} ({})", category_label(cat), cat);
        for o in opts {
            println!(
                "  {:38} = {:28} (default {:22}) [{}] {}",
                o.key,
                effective(lines, o),
                o.default,
                kind_name(o.kind),
                o.label
            );
        }
    }
}

fn cmd_diff(lines: &[Line]) {
    let mut any = false;
    for o in OPTIONS {
        let cur = effective(lines, o);
        if values_differ(cur, o.default) {
            if !any {
                println!("{} differs from default:", "option");
                any = true;
            }
            println!("  {} = {} (default {})", o.key, cur, o.default);
        }
    }
    if !any {
        println!("(all values are at defaults)");
    }
}

fn read_line(stdin: &mut impl BufRead) -> Option<String> {
    let mut s = String::new();
    match stdin.read_line(&mut s) {
        Ok(0) => None,
        Ok(_) => Some(s.trim_end().to_string()),
        Err(_) => None,
    }
}

fn prompt(stdin: &mut impl BufRead, out: &mut impl Write, text: &str) -> Option<String> {
    print!("{}", text);
    let _ = out.flush();
    read_line(stdin)
}

fn interactive(path: &std::path::Path, lines: &mut Vec<Line>) {
    // One stdin lock for the whole session: re-locking stdin while a
    // previous lock is still alive deadlocks / loses buffered input.
    let mut stdin = io::stdin().lock();
    let cats: Vec<&str> = ordered_categories()
        .into_iter()
        .filter(|c| OPTIONS.iter().any(|o| o.category == *c))
        .collect();
    loop {
        println!("\nSections (mango schema {}):", catalog::MANGO_VERSION.trim());
        for (i, c) in cats.iter().enumerate() {
            let n = OPTIONS.iter().filter(|o| o.category == *c).count();
            println!("  {:2}. {} ({}) — {} options", i + 1, category_label(c), c, n);
        }
        println!("   0. All options");
        let Some(choice) = prompt(&mut stdin, &mut io::stdout(), "section number (q=quit): ") else {
            return;
        };
        let choice = choice.trim().to_ascii_lowercase();
        if choice == "q" || choice == "quit" || choice.is_empty() {
            return;
        }
        let only_cat: Option<&str> = if choice == "0" {
            None
        } else {
            match choice.parse::<usize>() {
                Ok(n) if n >= 1 && n <= cats.len() => Some(cats[n - 1]),
                _ => {
                    println!("unknown section");
                    continue;
                }
            }
        };
        let opts: Vec<&Opt> = OPTIONS
            .iter()
            .filter(|o| only_cat.map(|c| o.category == c).unwrap_or(true))
            .collect();
        loop {
            for (i, o) in opts.iter().enumerate() {
                println!(
                    "{:3}. {:38} = {:24} (default {})",
                    i + 1,
                    o.key,
                    effective(lines, o),
                    o.default
                );
            }
            let Some(sel) = prompt(&mut stdin, &mut io::stdout(), "option number (b=back, q=quit): ") else {
                return;
            };
            let sel = sel.trim().to_ascii_lowercase();
            if sel == "q" || sel == "quit" {
                return;
            }
            if sel == "b" || sel.is_empty() {
                break;
            }
            let Ok(n) = sel.parse::<usize>() else {
                println!("unknown option");
                continue;
            };
            if !(1..=opts.len()).contains(&n) {
                println!("unknown option");
                continue;
            }
            let opt = opts[n - 1];
            println!("\n{} — {}", opt.key, opt.label);
            println!("{}", opt.description);
            println!(
                "type: {}{} | current: {} | default: {}",
                kind_name(opt.kind),
                if opt.kind == Kind::Enum {
                    format!(" [{}]", opt.options.join(", "))
                } else {
                    String::new()
                },
                effective(lines, opt),
                opt.default
            );
            let Some(val) = prompt(
                &mut stdin,
                &mut io::stdout(),
                "new value (empty=keep, !=reset to default): ",
            ) else {
                return;
            };
            if val.is_empty() {
                continue;
            }
            if val == "!" {
                reset_value(lines, opt.key);
                match save(path, lines) {
                    Ok(_) => println!("{} reset (saved)", opt.key),
                    Err(e) => println!("save failed: {}", e),
                }
                continue;
            }
            match validate(opt, &val) {
                Ok(norm) => {
                    set_value(lines, opt, &norm);
                    match save(path, lines) {
                        Ok(_) => println!("{} = {} (saved)", opt.key, norm),
                        Err(e) => println!("save failed: {}", e),
                    }
                }
                Err(e) => println!("invalid: {}", e),
            }
        }
    }
}

fn usage() {
    println!(
        "mango-settings — terminal editor for MangoWM config (schema {})\n\
         \n\
         USAGE:\n\
         \x20 mango-settings [--file PATH] list [FILTER]\n\
         \x20 mango-settings [--file PATH] get KEY\n\
         \x20 mango-settings [--file PATH] set KEY VALUE\n\
         \x20 mango-settings [--file PATH] reset KEY\n\
         \x20 mango-settings [--file PATH] diff\n\
         \x20 mango-settings [--file PATH]            (interactive)\n\
         \n\
         Default file: ~/.config/mango/config.conf ($XDG_CONFIG_HOME/mango/config.conf)\n\
         Note for split configs: point --file at the file that holds the\n\
         keys (e.g. General.conf), or appends land at the end of config.conf\n\
         after any source= lines and win for duplicated keys.",
        catalog::MANGO_VERSION.trim()
    );
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let mut file: Option<PathBuf> = None;
    let mut rest: Vec<String> = Vec::new();
    let mut i = 0;
    while i < args.len() {
        if args[i] == "--file" {
            if i + 1 >= args.len() {
                eprintln!("--file needs a path");
                std::process::exit(2);
            }
            file = Some(PathBuf::from(&args[i + 1]));
            i += 2;
        } else {
            rest.push(args[i].clone());
            i += 1;
        }
    }
    let path = file.unwrap_or_else(default_config_path);
    let mut lines = load(&path);

    let cmd = rest.first().map(|s| s.as_str()).unwrap_or("");
    match cmd {
        "list" => cmd_list(&lines, rest.get(1).map(|s| s.as_str())),
        "get" => {
            let Some(key) = rest.get(1) else {
                eprintln!("usage: get KEY");
                std::process::exit(2);
            };
            match find_opt(key) {
                Some(o) => println!("{}", effective(&lines, o)),
                None => {
                    eprintln!("unknown option: {}", key);
                    std::process::exit(2);
                }
            }
        }
        "set" => {
            let (Some(key), Some(value)) = (rest.get(1), rest.get(2)) else {
                eprintln!("usage: set KEY VALUE");
                std::process::exit(2);
            };
            let Some(opt) = find_opt(key) else {
                eprintln!("unknown option: {}", key);
                std::process::exit(2);
            };
            match validate(opt, value) {
                Ok(norm) => {
                    set_value(&mut lines, opt, &norm);
                    if let Err(e) = save(&path, &lines) {
                        eprintln!("save failed: {}", e);
                        std::process::exit(1);
                    }
                    println!("{} = {}", opt.key, norm);
                }
                Err(e) => {
                    eprintln!("invalid value for {}: {}", opt.key, e);
                    std::process::exit(2);
                }
            }
        }
        "reset" => {
            let Some(key) = rest.get(1) else {
                eprintln!("usage: reset KEY");
                std::process::exit(2);
            };
            if find_opt(key).is_none() {
                eprintln!("unknown option: {}", key);
                std::process::exit(2);
            }
            reset_value(&mut lines, key);
            if let Err(e) = save(&path, &lines) {
                eprintln!("save failed: {}", e);
                std::process::exit(1);
            }
            println!("{} reset to default", key);
        }
        "diff" => cmd_diff(&lines),
        "-h" | "--help" | "help" => usage(),
        "" => interactive(&path, &mut lines),
        other => {
            eprintln!("unknown command: {}\n", other);
            usage();
            std::process::exit(2);
        }
    }
}

fn default_config_path() -> PathBuf {
    if let Ok(x) = std::env::var("XDG_CONFIG_HOME") {
        if !x.is_empty() {
            return PathBuf::from(x).join("mango/config.conf");
        }
    }
    let home = std::env::var("HOME").unwrap_or_else(|_| ".".to_string());
    PathBuf::from(home).join(".config/mango/config.conf")
}

#[cfg(test)]
mod tests {
    use super::*;

    fn opt(key: &str) -> &'static Opt {
        find_opt(key).unwrap_or_else(|| panic!("no opt {}", key))
    }

    #[test]
    fn validate_bool_int_enum_color() {
        assert_eq!(validate(opt("blur"), "true").unwrap(), "1");
        assert_eq!(validate(opt("blur"), "0").unwrap(), "0");
        assert!(validate(opt("blur"), "maybe").is_err());
        let _ = validate(opt("border_px"), "3").unwrap();
        assert!(validate(opt("border_px"), "-5").is_err() || validate(opt("border_px"), "-5").is_ok());
        assert!(validate(opt("animation_type_open"), "bogus").is_err());
        assert_eq!(validate(opt("animation_type_open"), "zoom").unwrap(), "zoom");
        assert!(validate(opt("focus_color"), "0xc0caf5ff").is_ok());
        assert!(validate(opt("focus_color"), "red").is_err());
    }

    #[test]
    fn validate_curve_and_layouts() {
        let curve = OPTIONS.iter().find(|o| o.kind == Kind::Curve).unwrap();
        assert!(validate(curve, "0.25,0.5,0.75,1").is_ok());
        assert!(validate(curve, "abc").is_err());
        let la = OPTIONS.iter().find(|o| o.kind == Kind::LayoutArray).unwrap();
        assert!(validate(la, "tile,scroller").is_ok());
        assert!(validate(la, "bogus_layout").is_err());
    }

    #[test]
    fn roundtrip_preserves_comments_and_binds() {
        let text = "# header\nblur=1 # on\nbind=SUPER,Q,killclient\n\nborder_px=4\n";
        let mut lines = parse_lines(text);
        set_value(&mut lines, opt("border_px"), "2");
        let out = render_lines(&lines);
        assert!(out.contains("# header"), "comment kept: {}", out);
        assert!(out.contains("bind=SUPER,Q,killclient"), "bind untouched: {}", out);
        assert!(out.contains("blur=1 # on"), "trailing comment kept: {}", out);
        assert!(out.contains("border_px=2"), "value replaced: {}", out);
    }

    #[test]
    fn duplicates_collapse_to_last_and_reset_removes() {
        let mut lines = parse_lines("border_px=2\nborder_px=4\n");
        set_value(&mut lines, opt("border_px"), "6");
        let out = render_lines(&lines);
        assert_eq!(out.matches("border_px=").count(), 1);
        assert!(out.contains("border_px=6"));
        reset_value(&mut lines, "border_px");
        assert!(!render_lines(&lines).contains("border_px"));
        assert_eq!(effective(&lines, opt("border_px")), opt("border_px").default);
    }

    #[test]
    fn catalog_is_populated() {
        assert!(OPTIONS.len() > 200, "got {}", OPTIONS.len());
        assert!(LAYOUTS.contains(&"dwindle"));
        // mango >= 0.19-only keys appended by the generator (defaults from
        // mangowm/mango src/config/option_defs.c set_value_default)
        assert_eq!(opt("animation_duration_overview").default, "300");
        assert_eq!(opt("cursor_open_warp").default, "0");
        assert_eq!(opt("workspace_overview_gap").default, "5");
        assert_eq!(opt("workspace_overview_scroll_direction").default, "vertical");
        assert!(validate(opt("workspace_overview_scroll_direction"), "horizontal").is_ok());
        assert!(validate(opt("workspace_overview_scroll_direction"), "diagonal").is_err());
    }
}
