# Himbeere Theme for Zed

A dark theme with raspberry colors, ported from Geany's **Himbeere** color scheme (originally created by `commenthol` for [geany-themes](https://github.com/geany/geany-themes)).

## Palette

| Role | Color | Hex |
|---|---|---|
| Background (`base1`) | Dark charcoal | `#1a1c1e` |
| Foreground (`base0`) | Light gray (identifiers, functions, params, constants) | `#cccccc` |
| Raspberry (`berry`) | Keywords, builtin types, booleans/`nil`, `this`/`self`, tags, lifetimes, Python classes | `#e12d66` |
| Electric Cyan (`cyan`) | User types, preprocessor, macros, attributes, caret | `#25d0f0` |
| Neon Lime (`lime`) | Strings, escapes, JSON keys, Python decorators | `#65ff00` |
| Vivid Orange (`orange`) | Numbers, regular expressions, warnings | `#ff8000` |
| Blue-Grey (`bluegrey`) | Operators, brackets, punctuation | `#747e9e` |
| Comment Grey (`grey`) | Comments | `#777777` |
| Selection | Deep teal | `#083840` |
| Diff Added (`green`) | Added lines | `#859900` |
| Diff Changed (`blue`) | Modified lines | `#268bd2` |
| Diff Removed / Error (`red`) | Removed lines, errors | `#ff0000` |

## Local Development & Testing

To try this theme locally before publishing to the Zed Extension Registry:

1. Clone this repository:
   ```bash
   git clone https://github.com/OmarAlJarrah/zed-himbeere.git
   ```
2. Open **Zed**, open the **Extensions** panel (`Ctrl+Shift+X` / `Cmd+Shift+X`), and click **Install Dev Extension** (or run the `zed: install dev extension` action from the command palette).
3. Select the cloned `zed-himbeere` directory.
4. Open the theme selector (`Ctrl+K Ctrl+T` / `Cmd+K Cmd+T`) and select **Himbeere**.

## Optional: Exact Per-Language Data Types (Go + C++)

Zed themes share a single global `syntax` map, while Geany highlights C/C++ primitive types (`int`, `bool`, `void`, `double`) in **bold berry** (`primary`) and Go builtin types (`int`, `string`, `bool`, `error`) in **bold cyan** (`secondary`).

By default this theme follows `himbeere.conf` (`type.builtin` → bold `#e12d66`). To match **both** Geany C++ and Geany Go side-by-side (including in split panes), add these LSP semantic token rules (for `clangd` and `gopls`) to `~/.config/zed/settings.json` and run `editor: restart language server`:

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

## Attribution & License

- Original Geany color scheme **Himbeere** by `commenthol` ([geany-themes](https://github.com/geany/geany-themes)), licensed under GNU LGPL v2 or later.
- This Zed port is licensed under the **GNU Lesser General Public License v3.0 (LGPL-3.0)** — see [LICENSE](LICENSE).
