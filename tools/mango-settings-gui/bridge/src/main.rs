use mango_settings::{
    config_file_for_key, default_config_path, effective_in_config, find_opt,
    reset_in_config, save_config_file, set_in_config, values_differ,
    write_target_path, Config, Kind, Opt, CATEGORY_LABELS, CATEGORY_ORDER, LAYOUTS, OPTIONS,
    MANGO_VERSION,
};
use std::io::{Read, Write};
use std::net::TcpListener;
use std::path::{Path, PathBuf};
use std::process::Command;

fn main() {
    let mut port: u16 = 8787;
    let mut dist = PathBuf::from("dist");
    let mut config_path: Option<PathBuf> = None;
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--port" => port = args.next().and_then(|v| v.parse().ok()).unwrap_or(8787),
            "--dist" => dist = args.next().map(PathBuf::from).unwrap_or(dist),
            "--config" => config_path = args.next().map(PathBuf::from),
            "--dev" => {} // accepted, no-op
            "-h" | "--help" => {
                println!("mango-settings-bridge --port 8787 --dist dist [--config /path/to/config.conf]");
                return;
            }
            _ => {}
        }
    }
    let bind = format!("127.0.0.1:{port}");
    let listener = TcpListener::bind(&bind).unwrap_or_else(|e| {
        eprintln!("bind {bind} failed: {e}");
        std::process::exit(1);
    });
    println!("mango-settings GUI: http://{bind}/");
    if let Some(p) = &config_path {
        println!("config: {}", p.display());
    } else {
        println!("config: {} (default)", default_config_path().display());
    }
    for stream in listener.incoming() {
        let Ok(mut stream) = stream else { continue };
        let _ = handle(&mut stream, &dist, config_path.as_deref());
    }
}

fn handle(stream: &mut std::net::TcpStream, dist: &Path, default_cfg: Option<&Path>) -> std::io::Result<()> {
    let mut buf = [0u8; 65536];
    let mut read = 0usize;
    // read headers (and maybe body)
    loop {
        let n = stream.read(&mut buf[read..])?;
        if n == 0 { break; }
        read += n;
        if read >= 4 && buf[..read].windows(4).any(|w| w == b"\r\n\r\n") { break; }
        if read >= buf.len() { break; }
    }
    let req = String::from_utf8_lossy(&buf[..read]).to_string();
    let mut lines = req.lines();
    let req_line = lines.next().unwrap_or("");
    let mut parts = req_line.split_whitespace();
    let method = parts.next().unwrap_or("GET");
    let target = parts.next().unwrap_or("/");
    let (path, _query) = split_query(target);

    let mut content_length: usize = 0;
    let mut content_type = String::new();
    for line in lines.clone() {
        let l = line.to_ascii_lowercase();
        if let Some(v) = l.strip_prefix("content-length:") {
            content_length = v.trim().parse().unwrap_or(0);
        } else if let Some(v) = l.strip_prefix("content-type:") {
            content_type = v.trim().to_string();
        }
    }

    // read remaining body if needed
    let header_end = req.find("\r\n\r\n").map(|i| i + 4).unwrap_or(read);
    let mut body = if header_end <= read { buf[header_end..read].to_vec() } else { Vec::new() };
    while body.len() < content_length {
        let mut b = [0u8; 65536];
        let n = stream.read(&mut b)?;
        if n == 0 { break; }
        body.extend_from_slice(&b[..n]);
        if body.len() > 1024 * 1024 { break; }
    }
    body.truncate(content_length);
    let body_str = String::from_utf8_lossy(&body).to_string();

    // Security: never accept client-supplied config paths (bug 10). Always use server-configured root.
    let cfg_path = default_cfg
        .map(|p| p.to_path_buf())
        .unwrap_or_else(default_config_path);

    let resp = match (method, path.as_str()) {
        ("OPTIONS", p) if p.starts_with("/api/") => options_response(),
        ("GET", "/api/status") => json_response(200, &status_json()),
        ("GET", "/api/config") => json_response(200, &config_json(&cfg_path)),
        ("POST", "/api/set") => {
            if !content_type.starts_with("application/json") {
                json_response(415, "{\"ok\":false,\"error\":\"Content-Type must be application/json\"}")
            } else {
                let key = json_str(&body_str, "key").unwrap_or_default();
                let value = json_str(&body_str, "value").unwrap_or_default();
                let live = json_bool(&body_str, "live").unwrap_or(true);
                json_response(200, &set_json(&cfg_path, &key, &value, live))
            }
        }
        ("POST", "/api/reset") => {
            if !content_type.starts_with("application/json") {
                json_response(415, "{\"ok\":false,\"error\":\"Content-Type must be application/json\"}")
            } else {
                let key = json_str(&body_str, "key").unwrap_or_default();
                let live = json_bool(&body_str, "live").unwrap_or(true);
                json_response(200, &reset_json(&cfg_path, &key, live))
            }
        }
        ("GET", p) if p.starts_with("/api/") => json_response(404, "{\"ok\":false,\"error\":\"not found\"}"),
        ("GET", _) => serve_static(dist, &path),
        _ => json_response(404, "{\"ok\":false,\"error\":\"not found\"}"),
    };

    stream.write_all(&resp)?;
    stream.flush()?;
    Ok(())
}

fn split_query(target: &str) -> (String, String) {
    if let Some((p, q)) = target.split_once('?') {
        (p.to_string(), q.to_string())
    } else {
        (target.to_string(), String::new())
    }
}

// --- minimal JSON helpers (dep-free) ---
fn jstr(s: &str) -> String {
    let mut o = String::from("\"");
    for c in s.chars() {
        match c {
            '"' => o.push_str("\\\""),
            '\\' => o.push_str("\\\\"),
            '\n' => o.push_str("\\n"),
            '\r' => o.push_str("\\r"),
            '\t' => o.push_str("\\t"),
            c if c.is_control() => o.push_str(&format!("\\u{:04x}", c as u32)),
            c => o.push(c),
        }
    }
    o.push('"');
    o
}

fn find_key_pos(body: &str, key: &str) -> Option<usize> {
    let needle = format!("\"{}\"", key);
    let mut from = 0usize;
    while let Some(rel) = body[from..].find(&needle) {
        let pos = from + rel;
        // Boundary-aware: key must look like an object key: { "key": ... } or , "key": ...
        let before = body[..pos].chars().rev().find(|c| !c.is_whitespace());
        let after_idx = pos + needle.len();
        let after = body[after_idx..].chars().find(|c| !c.is_whitespace());
        if matches!(before, Some('{') | Some(',')) && matches!(after, Some(':')) {
            return Some(pos);
        }
        from = pos + needle.len();
    }
    None
}

fn json_str(body: &str, key: &str) -> Option<String> {
    // very small extractor for flat JSON objects with string/bool values
    let pos = find_key_pos(body, key)?;
    let needle_len = key.len() + 2;
    let rest = &body[pos + needle_len..];
    let colon = rest.find(':')?;
    let after = rest[colon + 1..].trim_start();
    if after.starts_with('"') {
        let mut out = String::new();
        let mut esc = false;
        for c in after[1..].chars() {
            if esc {
                match c { 'n' => out.push('\n'), 'r' => out.push('\r'), 't' => out.push('\t'), '"' => out.push('"'), '\\' => out.push('\\'), other => out.push(other) }
                esc = false;
            } else if c == '\\' { esc = true; }
            else if c == '"' { break; }
            else { out.push(c); }
        }
        Some(out)
    } else {
        None
    }
}

fn json_bool(body: &str, key: &str) -> Option<bool> {
    let pos = find_key_pos(body, key)?;
    let needle_len = key.len() + 2;
    let rest = &body[pos + needle_len..];
    let colon = rest.find(':')?;
    let after = rest[colon + 1..].trim_start();
    if after.starts_with("true") { Some(true) }
    else if after.starts_with("false") { Some(false) }
    else { None }
}

fn json_response(status: u16, body: &str) -> Vec<u8> {
    let reason = match status {
        200 => "OK",
        204 => "No Content",
        404 => "Not Found",
        415 => "Unsupported Media Type",
        500 => "Internal Server Error",
        _ => "OK",
    };
    let hdr = format!(
        "HTTP/1.1 {status} {reason}\r\nContent-Type: application/json; charset=utf-8\r\nContent-Length: {}\r\nAccess-Control-Allow-Origin: *\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n",
        body.as_bytes().len()
    );
    let mut out = hdr.into_bytes();
    out.extend_from_slice(body.as_bytes());
    out
}

fn options_response() -> Vec<u8> {
    let hdr = "HTTP/1.1 204 No Content
Access-Control-Allow-Origin: *
Access-Control-Allow-Methods: GET, POST, OPTIONS
Access-Control-Allow-Headers: Content-Type
Access-Control-Max-Age: 600
Cache-Control: no-store
Content-Length: 0
Connection: close

";
    hdr.as_bytes().to_vec()
}

fn serve_static(dist: &Path, req_path: &str) -> Vec<u8> {
    let mut p = req_path.trim_start_matches('/').to_string();
    if p.is_empty() { p = "index.html".to_string(); }
    // prevent traversal
    if p.contains("..") { return json_response(404, "{\"error\":\"not found\"}"); }
    let full = dist.join(&p);
    let (full, content_type) = if full.is_file() {
        (full.clone(), mime_for(&full))
    } else {
        // SPA fallback
        (dist.join("index.html"), "text/html; charset=utf-8")
    };
    match std::fs::read(&full) {
        Ok(bytes) => {
            let hdr = format!(
                "HTTP/1.1 200 OK\r\nContent-Type: {content_type}\r\nContent-Length: {}\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n",
                bytes.len()
            );
            let mut out = hdr.into_bytes();
            out.extend_from_slice(&bytes);
            out
        }
        Err(_) => json_response(404, "{\"error\":\"not found\"}"),
    }
}

fn mime_for(p: &Path) -> &'static str {
    match p.extension().and_then(|e| e.to_str()).unwrap_or("") {
        "html" => "text/html; charset=utf-8",
        "js" | "mjs" => "text/javascript; charset=utf-8",
        "css" => "text/css; charset=utf-8",
        "json" => "application/json; charset=utf-8",
        "svg" => "image/svg+xml",
        "png" => "image/png",
        "ico" => "image/x-icon",
        "woff2" => "font/woff2",
        _ => "application/octet-stream",
    }
}

fn status_json() -> String {
    let has_mmsg = Command::new("sh").arg("-c").arg("command -v mmsg >/dev/null 2>&1").status().map(|s| s.success()).unwrap_or(false);
    format!("{{\"ok\":true,\"mmsg\":{has_mmsg},\"version\":{}}}", jstr(MANGO_VERSION))
}

fn kind_str(k: Kind) -> &'static str {
    match k { Kind::Bool=>"bool", Kind::Int=>"int", Kind::Float=>"float", Kind::Str=>"string", Kind::Enum=>"enum", Kind::Color=>"color", Kind::Curve=>"curve", Kind::Preset=>"preset", Kind::LayoutArray=>"layout-array" }
}

fn config_json(cfg_path: &Path) -> String {
    match mango_settings::load_config_checked(cfg_path) {
        Ok(config) => config_json_from(&config),
        Err(e) => format!("{{\"ok\":false,\"error\":{}}}", jstr(&format!("failed to load config: {e}"))),
    }
}

fn config_json_from(config: &Config) -> String {
    let mut s = String::from("{");
    s.push_str(&format!("\"ok\":true,\"root\":{},", jstr(&config.root.display().to_string())));
    s.push_str(&format!("\"writeTarget\":{},", jstr(&write_target_path(config).display().to_string())));
    // files
    s.push_str("\"files\":[");
    for (i, f) in config.files.iter().enumerate() {
        if i>0 { s.push(','); }
        s.push_str(&format!("{{\"path\":{},\"exists\":{}}}", jstr(&f.path.display().to_string()), f.path.exists()));
    }
    s.push_str("],");
    // category labels/order
    s.push_str("\"categoryLabels\":{");
    for (i,(k,v)) in CATEGORY_LABELS.iter().enumerate() { if i>0 {s.push(',');} s.push_str(&format!("{}:{}", jstr(k), jstr(v))); }
    s.push_str("},");
    s.push_str("\"categoryOrder\":[");
    for (i,c) in CATEGORY_ORDER.iter().enumerate() { if i>0 {s.push(',');} s.push_str(&jstr(c)); }
    s.push_str("],");
    s.push_str("\"layouts\":[");
    for (i,l) in LAYOUTS.iter().enumerate() { if i>0 {s.push(',');} s.push_str(&jstr(l)); }
    s.push_str("],");
    // options with effective value + owner
    s.push_str("\"options\":[");
    for (i, o) in OPTIONS.iter().enumerate() {
        if i>0 { s.push(','); }
        let eff = effective_in_config(config, o);
        let owner = config_file_for_key(config, o.key).path.display().to_string();
        let differs = values_differ(eff, o.default);
        s.push('{');
        s.push_str(&format!("\"key\":{},", jstr(o.key)));
        s.push_str(&format!("\"kind\":{},", jstr(kind_str(o.kind))));
        s.push_str(&format!("\"default\":{},", jstr(o.default)));
        s.push_str(&format!("\"label\":{},", jstr(o.label)));
        s.push_str(&format!("\"description\":{},", jstr(o.description)));
        s.push_str(&format!("\"category\":{},", jstr(o.category)));
        if let Some(min) = o.min { s.push_str(&format!("\"min\":{},", min)); }
        if let Some(max) = o.max { s.push_str(&format!("\"max\":{},", max)); }
        if !o.options.is_empty() {
            s.push_str("\"options\":[");
            for (j, v) in o.options.iter().enumerate() { if j>0 {s.push(',');} s.push_str(&jstr(v)); }
            s.push_str("],");
        }
        s.push_str(&format!("\"aliases\":{},", jstr(o.aliases)));
        s.push_str(&format!("\"value\":{},", jstr(eff)));
        s.push_str(&format!("\"owner\":{},", jstr(&owner)));
        s.push_str(&format!("\"differs\":{}", if differs {"true"} else {"false"}));
        s.push('}');
    }
    s.push_str("],");
    s.push_str(&format!("\"mangoVersion\":{}", jstr(MANGO_VERSION)));
    s.push('}');
    s
}

fn has_mmsg() -> bool {
    Command::new("sh").arg("-c").arg("command -v mmsg >/dev/null 2>&1").status().map(|s| s.success()).unwrap_or(false)
}

fn live_apply(opt: &Opt, value: &str) -> (bool, String) {
    if !has_mmsg() {
        return (false, "mmsg not found; saved to config only".to_string());
    }
    // Comma values cannot be sent via mmsg setoption (comma-tokenized dispatch) — persist then reload.
    if value.contains(',') {
        let out = Command::new("mmsg").args(["dispatch", "reload_config"]).output();
        return match out {
            Ok(o) if o.status.success() => (true, "applied via reload_config (value contains comma)".to_string()),
            Ok(o) => (false, format!("reload_config failed: {}", String::from_utf8_lossy(&o.stderr).trim())),
            Err(e) => (false, format!("reload_config failed: {e}")),
        };
    }
    let arg = format!("setoption,{},{}", opt.key, value);
    let out = Command::new("mmsg").args(["dispatch", &arg]).output();
    match out {
        Ok(o) if o.status.success() => (true, "applied live via mmsg setoption".to_string()),
        Ok(o) => {
            let err = String::from_utf8_lossy(&o.stderr).trim().to_string();
            (false, if err.is_empty() { "mmsg setoption failed".to_string() } else { format!("mmsg setoption failed: {err}") })
        }
        Err(e) => (false, format!("mmsg failed: {e}")),
    }
}

fn live_reload() -> (bool, String) {
    if !has_mmsg() { return (false, "mmsg not found; saved to config only".to_string()); }
    let out = Command::new("mmsg").args(["dispatch", "reload_config"]).output();
    match out {
        Ok(o) if o.status.success() => (true, "applied via reload_config".to_string()),
        Ok(o) => (false, format!("reload_config failed: {}", String::from_utf8_lossy(&o.stderr).trim())),
        Err(e) => (false, format!("reload_config failed: {e}")),
    }
}

fn set_json(cfg_path: &Path, key: &str, value: &str, live: bool) -> String {
    let Some(opt) = find_opt(key) else {
        return format!("{{\"ok\":false,\"error\":{}}}", jstr(&format!("unknown option: {key}")));
    };
    let norm = match mango_settings::validate(opt, value) {
        Ok(v) => v,
        Err(e) => return format!("{{\"ok\":false,\"error\":{}}}", jstr(&e)),
    };
    let mut config = match mango_settings::load_config_checked(cfg_path) {
        Ok(c) => c,
        Err(e) => return format!("{{\"ok\":false,\"error\":{}}}", jstr(&format!("failed to load config: {e}"))),
    };
    let idx = set_in_config(&mut config, opt, &norm);
    if let Err(e) = save_config_file(&config, idx) {
        return format!("{{\"ok\":false,\"error\":{}}}", jstr(&format!("save failed: {e}")));
    }
    let (applied, apply_msg) = if live { live_apply(opt, &norm) } else { (false, "live preview off".to_string()) };
    let owner = config.files[idx].path.display().to_string();
    let mut s = String::from("{\"ok\":true,");
    s.push_str(&format!("\"key\":{},", jstr(key)));
    s.push_str(&format!("\"value\":{},", jstr(&norm)));
    s.push_str(&format!("\"owner\":{},", jstr(&owner)));
    s.push_str(&format!("\"applied\":{},", if applied {"true"} else {"false"}));
    s.push_str(&format!("\"applyMsg\":{},", jstr(&apply_msg)));
    s.push_str(&format!("\"config\":{}", config_json_from(&config)));
    s.push('}');
    s
}

fn reset_json(cfg_path: &Path, key: &str, live: bool) -> String {
    let Some(opt) = find_opt(key) else {
        return format!("{{\"ok\":false,\"error\":{}}}", jstr(&format!("unknown option: {key}")));
    };
    let mut config = match mango_settings::load_config_checked(cfg_path) {
        Ok(c) => c,
        Err(e) => return format!("{{\"ok\":false,\"error\":{}}}", jstr(&format!("failed to load config: {e}"))),
    };
    let (owner, effective) = match reset_in_config(&mut config, opt) {
        Some((idx, eff)) => {
            if let Err(e) = save_config_file(&config, idx) {
                return format!("{{\"ok\":false,\"error\":{}}}", jstr(&format!("save failed: {e}")));
            }
            (config.files[idx].path.display().to_string(), eff)
        }
        None => (write_target_path(&config).display().to_string(), opt.default.to_string()),
    };
    // Live-apply the actual effective value so persisted and running state match.
    let (applied, apply_msg) = if live {
        if effective.contains(',') { live_reload() } else { live_apply(opt, &effective) }
    } else {
        (false, "live preview off".to_string())
    };
    let mut s = String::from("{\"ok\":true,");
    s.push_str(&format!("\"key\":{},", jstr(key)));
    s.push_str(&format!("\"value\":{},", jstr(&effective)));
    s.push_str(&format!("\"owner\":{},", jstr(&owner)));
    s.push_str(&format!("\"applied\":{},", if applied {"true"} else {"false"}));
    s.push_str(&format!("\"applyMsg\":{},", jstr(&apply_msg)));
    s.push_str(&format!("\"config\":{}", config_json_from(&config)));
    s.push('}');
    s
}
