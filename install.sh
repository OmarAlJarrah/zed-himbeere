#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${HIMBEERE_REPO_URL:-https://github.com/OmarAlJarrah/zed-himbeere.git}"
THEME_NAME="Himbeere"
THEME_FILE="himbeere.json"
ACTIVATE=1
FORCE_CLONE=0

usage() {
  cat <<'EOF'
Install the Himbeere theme for Zed (Linux & macOS).

Usage:
  install.sh [options]

Options:
  --no-activate   Install the theme file without updating Zed's settings.json
  --clone         Always clone from GitHub even when run inside a local checkout
  -h, --help      Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --no-activate) ACTIVATE=0 ;;
    --clone) FORCE_CLONE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
  shift
done

OS="$(uname -s)"
case "$OS" in
  Linux|Darwin) ;;
  *)
    echo "Unsupported OS: $OS (this script supports Linux and macOS)." >&2
    exit 1
    ;;
esac

ZED_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/zed"
ZED_THEMES_DIR="$ZED_CONFIG_DIR/themes"
ZED_SETTINGS="$ZED_CONFIG_DIR/settings.json"

TMP_DIR=""
cleanup() {
  if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
  fi
}
trap cleanup EXIT

SOURCE_THEME=""
if [ "$FORCE_CLONE" -eq 0 ] && [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  if [ -f "$SCRIPT_DIR/themes/$THEME_FILE" ]; then
    SOURCE_THEME="$SCRIPT_DIR/themes/$THEME_FILE"
  fi
fi

if [ -z "$SOURCE_THEME" ]; then
  if ! command -v git >/dev/null 2>&1; then
    echo "Error: git is required to clone $REPO_URL." >&2
    exit 1
  fi
  TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/zed-himbeere.XXXXXX")"
  echo "Cloning $REPO_URL..."
  git clone --depth 1 --quiet "$REPO_URL" "$TMP_DIR/repo"
  SOURCE_THEME="$TMP_DIR/repo/themes/$THEME_FILE"
fi

if [ ! -f "$SOURCE_THEME" ]; then
  echo "Error: could not find themes/$THEME_FILE." >&2
  exit 1
fi

mkdir -p "$ZED_THEMES_DIR"
cp "$SOURCE_THEME" "$ZED_THEMES_DIR/$THEME_FILE"
echo "Installed theme to $ZED_THEMES_DIR/$THEME_FILE"

if [ "$ACTIVATE" -eq 0 ]; then
  echo "Done. Select \"$THEME_NAME\" in Zed via Theme Selector (Ctrl+K Ctrl+T / Cmd+K Cmd+T)."
  exit 0
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Warning: python3 not found; skipped updating $ZED_SETTINGS."
  echo "Select \"$THEME_NAME\" in Zed via Theme Selector (Ctrl+K Ctrl+T / Cmd+K Cmd+T)."
  exit 0
fi

python3 - "$ZED_SETTINGS" "$THEME_NAME" <<'PY'
import os
import shutil
import sys
import tempfile

settings_path, theme_name = sys.argv[1], sys.argv[2]

def skip_ws_and_comments(s, i):
    n = len(s)
    while i < n:
        ch = s[i]
        if ch in " \t\r\n":
            i += 1
        elif ch == "/" and i + 1 < n and s[i + 1] == "/":
            i += 2
            while i < n and s[i] != "\n":
                i += 1
        elif ch == "/" and i + 1 < n and s[i + 1] == "*":
            i += 2
            while i + 1 < n and not (s[i] == "*" and s[i + 1] == "/"):
                i += 1
            i = min(i + 2, n)
        else:
            break
    return i

def scan_string(s, i):
    n = len(s)
    assert s[i] == '"'
    i += 1
    while i < n:
        ch = s[i]
        if ch == "\\":
            i += 2
        elif ch == '"':
            return i + 1
        else:
            i += 1
    raise ValueError("Unterminated string literal")

def scan_value(s, i):
    n = len(s)
    ch = s[i]
    if ch == '"':
        return scan_string(s, i)
    if ch in "{[":
        close = "}" if ch == "{" else "]"
        i += 1
        while i < n:
            i = skip_ws_and_comments(s, i)
            if i >= n:
                break
            if s[i] == close:
                return i + 1
            if s[i] in ",:":
                i += 1
            else:
                i = scan_value(s, i)
        raise ValueError(f"Unterminated {ch}")
    while i < n and s[i] not in ",}] \t\r\n/":
        i += 1
    return i

def parse_object_entries(s, obj_start):
    """Return (entries, close_idx) for object starting at '{'.
    Each entry is (key_str, val_start, val_end)."""
    n = len(s)
    i = obj_start + 1
    entries = []
    while i < n:
        i = skip_ws_and_comments(s, i)
        if i >= n:
            raise ValueError("Unterminated object")
        if s[i] == "}":
            return entries, i
        if s[i] == ",":
            i += 1
            continue
        if s[i] != '"':
            raise ValueError(f"Expected string key at offset {i}")
        k_end = scan_string(s, i)
        key = s[i + 1 : k_end - 1]
        i = skip_ws_and_comments(s, k_end)
        if i >= n or s[i] != ":":
            raise ValueError(f"Expected ':' after key {key!r}")
        i = skip_ws_and_comments(s, i + 1)
        v_end = scan_value(s, i)
        entries.append((key, i, v_end))
        i = v_end
    raise ValueError("Unterminated object")

def insert_into_object(s, obj_start, entries, close_idx, lines_to_add, indent="  "):
    block = ",\n".join(f"{indent}{line}" for line in lines_to_add)
    if not entries:
        return s[: obj_start + 1] + "\n" + block + "\n" + s[close_idx:]
    last_val_end = entries[-1][2]
    between = s[last_val_end:close_idx]
    # Check if there is already a trailing comma outside comments
    j = skip_ws_and_comments(s, last_val_end)
    has_comma = j < close_idx and s[j] == ","
    prefix_end = j + 1 if has_comma else last_val_end
    comma = "" if has_comma else ","
    # Preserve newline before closing brace
    closing_line_start = s.rfind("\n", obj_start, close_idx)
    close_indent = s[closing_line_start + 1 : close_idx] if closing_line_start != -1 else ""
    tail = s[prefix_end:close_idx].rstrip(" \t")
    if tail and not tail.endswith("\n"):
        tail += "\n"
    elif not tail:
        tail = "\n"
    return s[:prefix_end] + comma + tail + block + "\n" + close_indent + s[close_idx:]

def update_theme_in_jsonc(raw, theme):
    stripped = raw.strip()
    if not stripped:
        return f'{{\n  "theme": "{theme}"\n}}\n', "created"
    root = skip_ws_and_comments(raw, 0)
    if root >= len(raw) or raw[root] != "{":
        raise ValueError("Root JSON value is not an object")
    entries, close_idx = parse_object_entries(raw, root)
    theme_entry = next((e for e in entries if e[0] == "theme"), None)
    if theme_entry is None:
        updated = insert_into_object(raw, root, entries, close_idx, [f'"theme": "{theme}"'], "  ")
        return updated, "added"

    _, v_start, v_end = theme_entry
    if raw[v_start] == '"':
        return raw[:v_start] + f'"{theme}"' + raw[v_end:], "updated_string"
    if raw[v_start] == "{":
        sub = raw[v_start:v_end]
        sub_entries, sub_close = parse_object_entries(sub, 0)
        # Apply replacements from right to left so offsets stay valid
        replacements = []
        seen = set()
        for k, ks, ke in sub_entries:
            if k == "dark":
                replacements.append((ks, ke, f'"{theme}"'))
                seen.add("dark")
            elif k == "mode":
                replacements.append((ks, ke, '"dark"'))
                seen.add("mode")
        for ks, ke, rep in sorted(replacements, reverse=True):
            sub = sub[:ks] + rep + sub[ke:]
        missing = []
        if "mode" not in seen:
            missing.append('"mode": "dark"')
        if "dark" not in seen:
            missing.append(f'"dark": "{theme}"')
        if missing:
            sub_entries, sub_close = parse_object_entries(sub, 0)
            sub = insert_into_object(sub, 0, sub_entries, sub_close, missing, "    ")
        return raw[:v_start] + sub + raw[v_end:], "updated_object"

    raise ValueError("Unexpected value type for 'theme'")

os.makedirs(os.path.dirname(settings_path), exist_ok=True)
existed = os.path.exists(settings_path)
raw = open(settings_path, "r", encoding="utf-8").read() if existed else ""

try:
    updated, action = update_theme_in_jsonc(raw, theme_name)
except ValueError as exc:
    print(f"Warning: could not parse {settings_path} ({exc}); leaving it untouched.", file=sys.stderr)
    print(f'Select "{theme_name}" manually in Zed via Theme Selector (Ctrl+K Ctrl+T / Cmd+K Cmd+T).')
    sys.exit(0)

if existed and updated != raw:
    backup_path = settings_path + ".bak"
    shutil.copy2(settings_path, backup_path)
    print(f"Backed up existing settings to {backup_path}")

fd, tmp_path = tempfile.mkstemp(dir=os.path.dirname(settings_path), prefix=".settings.", suffix=".tmp")
try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(updated)
    os.replace(tmp_path, settings_path)
finally:
    if os.path.exists(tmp_path):
        os.unlink(tmp_path)

if action == "updated_object":
    print(f'Set active Zed theme to "{theme_name}" (mode: "dark", light theme preserved) in {settings_path}')
else:
    print(f'Set active Zed theme to "{theme_name}" in {settings_path}')
PY

echo "Done! Restart or reload Zed if the theme doesn't appear immediately."
