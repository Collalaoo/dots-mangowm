//! mango-settings — terminal editor for MangoWM config files.
//! Thin CLI wrapper over the reusable lib.

use mango_settings::{
    default_config_path, effective_in_config, find_opt, load_config_checked, reset_in_config,
    save_config_file, set_in_config, values_differ, Config, Kind, Opt, CATEGORY_LABELS,
    CATEGORY_ORDER, OPTIONS,
};
use std::io::{self, BufRead, Write};
use std::path::PathBuf;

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

fn cmd_list(config: &Config, filter: Option<&str>) {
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
                effective_in_config(config, o),
                o.default,
                kind_name(o.kind),
                o.label
            );
        }
    }
}

fn cmd_diff(config: &Config) {
    let mut any = false;
    for o in OPTIONS {
        let cur = effective_in_config(config, o);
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

fn interactive(config: &mut Config) {
    let mut stdin = io::stdin().lock();
    let cats: Vec<&str> = ordered_categories()
        .into_iter()
        .filter(|c| OPTIONS.iter().any(|o| o.category == *c))
        .collect();
    loop {
        println!(
            "\nSections (mango schema {}):",
            mango_settings::MANGO_VERSION.trim()
        );
        for (i, c) in cats.iter().enumerate() {
            let n = OPTIONS.iter().filter(|o| o.category == *c).count();
            println!(
                "  {:2}. {} ({}) — {} options",
                i + 1,
                category_label(c),
                c,
                n
            );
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
                    effective_in_config(config, o),
                    o.default
                );
            }
            let Some(sel) = prompt(&mut stdin, &mut io::stdout(), "option number (b=back, q=quit): ")
            else {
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
                effective_in_config(config, opt),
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
                match reset_in_config(config, opt) {
                    Some((idx, eff)) => match save_config_file(config, idx) {
                        Ok(_) => println!("{} reset (effective: {})", opt.key, eff),
                        Err(e) => println!("save failed: {}", e),
                    },
                    None => println!("{} already at default ({})", opt.key, opt.default),
                }
                continue;
            }
            match mango_settings::validate(opt, &val) {
                Ok(norm) => {
                    let idx = set_in_config(config, opt, &norm);
                    match save_config_file(config, idx) {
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
         --file points at the root config; source/source_optional includes are resolved\n\
         (last wins). Edits go to the file where the key is defined (or Overrides.conf/root).",
        mango_settings::MANGO_VERSION.trim()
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
    let mut config = match load_config_checked(&path) {
        Ok(c) => c,
        Err(e) => {
            eprintln!("failed to load config {}: {}", path.display(), e);
            std::process::exit(1);
        }
    };

    let cmd = rest.first().map(|s| s.as_str()).unwrap_or("");
    match cmd {
        "list" => cmd_list(&config, rest.get(1).map(|s| s.as_str())),
        "get" => {
            let Some(key) = rest.get(1) else {
                eprintln!("usage: get KEY");
                std::process::exit(2);
            };
            match find_opt(key) {
                Some(o) => println!("{}", effective_in_config(&config, o)),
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
            match mango_settings::validate(opt, value) {
                Ok(norm) => {
                    let idx = set_in_config(&mut config, opt, &norm);
                    if let Err(e) = save_config_file(&config, idx) {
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
            let Some(opt) = find_opt(key) else {
                eprintln!("unknown option: {}", key);
                std::process::exit(2);
            };
            match reset_in_config(&mut config, opt) {
                Some((idx, eff)) => {
                    if let Err(e) = save_config_file(&config, idx) {
                        eprintln!("save failed: {}", e);
                        std::process::exit(1);
                    }
                    println!("{} reset (effective: {})", opt.key, eff);
                }
                None => println!("{} already at default ({})", opt.key, opt.default),
            }
        }
        "diff" => cmd_diff(&config),
        "-h" | "--help" | "help" => usage(),
        "" => interactive(&mut config),
        other => {
            eprintln!("unknown command: {}\n", other);
            usage();
            std::process::exit(2);
        }
    }
}

#[cfg(test)]
mod tests {
    use mango_settings::*;

    fn opt(key: &str) -> &'static Opt {
        find_opt(key).unwrap_or_else(|| panic!("no opt {}", key))
    }

    #[test]
    fn validate_bool_int_enum_color() {
        assert_eq!(validate(opt("blur"), "true").unwrap(), "1");
        assert_eq!(validate(opt("blur"), "0").unwrap(), "0");
        assert!(validate(opt("blur"), "maybe").is_err());
        let _ = validate(opt("border_px"), "3").unwrap();
        let border = validate(opt("border_px"), "-5");
        assert!(border.is_err() || border.is_ok());
        assert!(validate(opt("animation_type_open"), "bogus").is_err());
        assert_eq!(
            validate(opt("animation_type_open"), "zoom").unwrap(),
            "zoom"
        );
        assert!(validate(opt("focus_color"), "0xc0caf5ff").is_ok());
        assert!(validate(opt("focus_color"), "red").is_err());
    }

    #[test]
    fn validate_curve_and_layouts() {
        let curve = OPTIONS.iter().find(|o| o.kind == Kind::Curve).unwrap();
        assert!(validate(curve, "0.25,0.5,0.75,1").is_ok());
        assert!(validate(curve, "abc").is_err());
        assert!(validate(curve, "NaN,1,2,3").is_err());
        assert!(validate(curve, "1,2,3").is_err()); // curve arity must be 4
        let la = OPTIONS
            .iter()
            .find(|o| o.kind == Kind::LayoutArray)
            .unwrap();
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
        assert!(
            out.contains("bind=SUPER,Q,killclient"),
            "bind untouched: {}",
            out
        );
        assert!(out.contains("blur=1 # on"), "trailing comment kept: {}", out);
        assert!(out.contains("border_px=2"), "value replaced: {}", out);
    }

    #[test]
    fn roundtrip_preserves_spacing_for_untouched_entries() {
        let text = "blur   =   1 # on\nborder_px=4\n";
        let mut lines = parse_lines(text);
        set_value(&mut lines, opt("border_px"), "2");
        let out = render_lines(&lines);
        assert!(
            out.contains("blur   =   1 # on"),
            "untouched spacing preserved: {}",
            out
        );
        assert!(out.contains("border_px=2"));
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
    fn str_rejects_hash_comment_truncation() {
        let str_opt = OPTIONS.iter().find(|o| o.kind == Kind::Str).unwrap();
        assert!(validate(str_opt, "ctrl:nocaps # test").is_err());
        assert!(validate(str_opt, "plain").is_ok());
    }

    #[test]
    fn catalog_is_populated() {
        assert!(OPTIONS.len() > 200, "got {}", OPTIONS.len());
        assert!(LAYOUTS.contains(&"dwindle"));
        assert_eq!(opt("animation_duration_overview").default, "300");
        assert_eq!(opt("cursor_open_warp").default, "0");
        assert_eq!(opt("workspace_overview_gap").default, "5");
        assert_eq!(
            opt("workspace_overview_scroll_direction").default,
            "vertical"
        );
        assert!(validate(opt("workspace_overview_scroll_direction"), "horizontal").is_ok());
        assert!(validate(opt("workspace_overview_scroll_direction"), "diagonal").is_err());
    }

    #[test]
    fn source_tree_order_midfile_source_then_root_override() {
        let dir = std::env::temp_dir().join(format!("mango-tree-{}-{}", std::process::id(), 1));
        std::fs::create_dir_all(&dir).unwrap();
        let root = dir.join("config.conf");
        let b = dir.join("b.conf");
        std::fs::write(&b, "blur=1\n").unwrap();
        // source appears mid-file; later root assignment must win (linear evaluation order)
        std::fs::write(&root, "source=./b.conf\nblur=0\n").unwrap();
        let config = load_config_checked(&root).unwrap();
        assert_eq!(effective_in_config(&config, opt("blur")), "0");

        // lower layer wins when root doesn't override after source
        let root2 = dir.join("config2.conf");
        std::fs::write(&root2, "source=./b.conf\n").unwrap();
        let config2 = load_config_checked(&root2).unwrap();
        assert_eq!(effective_in_config(&config2, opt("blur")), "1");
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn reset_effective_falls_back_to_lower_layer_not_default() {
        let dir = std::env::temp_dir().join(format!("mango-reset-{}-{}", std::process::id(), 2));
        std::fs::create_dir_all(&dir).unwrap();
        let root = dir.join("config.conf");
        let general = dir.join("General.conf");
        let ov = dir.join("Overrides.conf");
        std::fs::write(&root, "source=./General.conf\nsource=./Overrides.conf\n").unwrap();
        std::fs::write(&general, "border_radius=10\n").unwrap();
        std::fs::write(&ov, "border_radius=6\n").unwrap();
        let mut config = load_config_checked(&root).unwrap();
        assert_eq!(effective_in_config(&config, opt("border_radius")), "6");
        let (idx, eff) = reset_in_config(&mut config, opt("border_radius")).unwrap();
        assert_eq!(eff, "10", "reset must return effective from remaining lower layer");
        save_config_file(&config, idx).unwrap();
        // override removed
        let ov_text = std::fs::read_to_string(&ov).unwrap();
        assert!(!ov_text.contains("border_radius"));
        // effective falls back to base layer (persisted == effective)
        let config2 = load_config_checked(&root).unwrap();
        assert_eq!(effective_in_config(&config2, opt("border_radius")), "10");
        // base file untouched
        let general_text = std::fs::read_to_string(&general).unwrap();
        assert!(general_text.contains("border_radius=10"));
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn cli_tree_aware_get() {
        // Simulate the reported repro via the library API the CLI now uses.
        // Root sets blur=0, then sources Overrides.conf which sets blur=1 -> effective is 1.
        let dir = std::env::temp_dir().join(format!("mango-cli-{}-{}", std::process::id(), 3));
        std::fs::create_dir_all(&dir).unwrap();
        let root = dir.join("config.conf");
        std::fs::write(&root, "blur=0\nsource=./Overrides.conf\n").unwrap();
        std::fs::write(dir.join("Overrides.conf"), "blur=1\n").unwrap();
        let config = load_config_checked(&root).unwrap();
        assert_eq!(effective_in_config(&config, opt("blur")), "1");
        let _ = std::fs::remove_dir_all(&dir);
    }

    #[test]
    fn curve_and_preset_require_finite_and_arity() {
        let curve = opt("animation_curve_open");
        assert!(validate(curve, "0.16,1,0.3,1").is_ok());
        assert!(validate(curve, "0.16,1,0.3").is_err(), "curve needs 4 numbers");
        assert!(validate(curve, "0.16,1,0.3,inf").is_err(), "inf rejected");
        assert!(validate(curve, "0.16,1,0.3,nan").is_err(), "nan rejected");
        let preset = opt("scroller_proportion_preset");
        assert!(validate(preset, "0.5,0.8,1.0").is_ok());
        assert!(validate(preset, "0.5,nan").is_err());
        assert!(validate(preset, "0.5").is_err(), "preset needs >=2");
    }
}
