<div align="center">

# Himbeere for Zed

**A high-contrast dark theme with raspberry, electric cyan, and neon lime accents.**  
Ported from Geany's classic **Himbeere** color scheme.

![Himbeere theme in Zed — Go](screenshots/go.png)

</div>

---

## Screenshots

<table>
  <tr>
    <td align="center">
      <strong>C++</strong><br />
      <img src="screenshots/cpp.png" alt="Himbeere theme — C++" />
    </td>
    <td align="center">
      <strong>Python</strong><br />
      <img src="screenshots/python.png" alt="Himbeere theme — Python" />
    </td>
  </tr>
  <tr>
    <td align="center">
      <strong>Rust</strong><br />
      <img src="screenshots/rust.png" alt="Himbeere theme — Rust" />
    </td>
    <td align="center">
      <strong>TypeScript</strong><br />
      <img src="screenshots/typescript.png" alt="Himbeere theme — TypeScript" />
    </td>
  </tr>
  <tr>
    <td align="center">
      <strong>HTML</strong><br />
      <img src="screenshots/html.png" alt="Himbeere theme — HTML" />
    </td>
    <td align="center">
      <strong>CSS</strong><br />
      <img src="screenshots/css.png" alt="Himbeere theme — CSS" />
    </td>
  </tr>
</table>

*Click any screenshot to view full resolution.*

---

## Install

> **Note:** Submission to the official Zed Extensions Store is currently **awaiting PR merge**. In the meantime, you can install from source using the script below or load it as a dev extension.

### Quick Install (Linux & macOS)

Clones the repository, copies the theme to `~/.config/zed/themes/`, and sets **Himbeere** as your active theme in `~/.config/zed/settings.json` (creating a `settings.json.bak` backup first):

```bash
curl -fsSL https://raw.githubusercontent.com/OmarAlJarrah/zed-himbeere/main/install.sh | bash
```

Prefer to pick the theme yourself without editing `settings.json`? Pass `--no-activate`:

```bash
curl -fsSL https://raw.githubusercontent.com/OmarAlJarrah/zed-himbeere/main/install.sh | bash -s -- --no-activate
```

### Manual / Dev Extension

1. Clone this repository:
   ```bash
   git clone https://github.com/OmarAlJarrah/zed-himbeere.git
   ```
2. Run `./install.sh`, **or** in **Zed** open **Extensions** (`Ctrl+Shift+X` / `Cmd+Shift+X`), click **Install Dev Extension**, and select the cloned `zed-himbeere` folder.
3. Choose **Himbeere** from the Theme Selector (`Ctrl+K Ctrl+T` / `Cmd+K Cmd+T`).

---

## Palette

| Swatch | Color | Swatch | Color |
| --- | --- | --- | --- |
| Background | `#1a1c1e` | Berry | `#e12d66` |
| Gutter | `#303030` | Cyan | `#25d0f0` |
| Active Line | `#000000` | Lime | `#65ff00` |
| Selection | `#083840` | Orange | `#ff8000` |
| Foreground | `#cccccc` | Blue-Grey | `#747e9e` |
| Comments | `#777777` | Added / Changed / Removed | `#859900` `#268bd2` `#ff0000` |

---

<details>
<summary><strong>Tip:</strong> Match Geany's exact Go &amp; C++ type colors side by side</summary>

Add this to your Zed `settings.json`, then run **`editor: restart language server`**:

```json
{
  "languages": {
    "Go": { "semantic_tokens": "combined" },
    "C++": { "semantic_tokens": "combined" }
  },
  "global_lsp_settings": {
    "semantic_token_rules": [
      { "token_modifiers": ["deduced"], "style": ["keyword"], "font_weight": "bold" },
      { "token_type": "type", "token_modifiers": ["defaultLibrary"], "foreground_color": "#25d0f0", "font_weight": "bold" },
      { "token_type": "variable", "token_modifiers": ["readonly", "defaultLibrary"], "style": ["keyword"], "font_weight": "bold" },
      { "token_type": "class", "token_modifiers": ["defaultLibrary"], "style": ["variable"], "font_weight": "normal" },
      { "token_type": "class", "style": ["type"], "font_weight": "normal" },
      { "token_type": "macro", "style": ["variable"], "font_weight": "normal" },
      { "token_type": "variable", "token_modifiers": ["readonly"], "style": ["variable"], "font_weight": "normal" },
      { "token_type": "enumMember", "style": ["variable"], "font_weight": "normal" },
      { "token_type": "typeParameter", "style": ["variable"], "font_weight": "normal" }
    ]
  }
}
```

</details>

---

## Credits & License

Originally designed by **commenthol** for [geany-themes](https://github.com/geany/geany-themes).  
Licensed under the **GNU LGPL v3.0** — see [LICENSE](LICENSE).
