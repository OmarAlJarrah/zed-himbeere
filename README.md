# Himbeere Theme for Zed

A dark theme with raspberry colors, ported from Geany's **Himbeere** color scheme (originally created by `commenthol` for [geany-themes](https://github.com/geany/geany-themes)).

## Palette

| Role | Color | Hex |
|---|---|---|
| Background (`base1`) | Dark charcoal | `#1a1c1e` |
| Foreground (`base0`) | Light gray (identifiers, functions, params, constants) | `#cccccc` |
| Raspberry (`berry`) | Keywords, booleans/`nil`, tags, lifetimes, Python classes | `#e12d66` |
| Electric Cyan (`cyan`) | Types, builtin types, preprocessor, macros, attributes, caret | `#25d0f0` |
| Neon Lime (`lime`) | Strings, escapes, JSON keys, Python decorators | `#65ff00` |
| Vivid Orange (`orange`) | Numbers, regular expressions, warnings | `#ff8000` |
| Blue-Grey (`bluegrey`) | Operators, punctuation, special variables | `#747e9e` |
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

## Attribution & License

- Original Geany color scheme **Himbeere** by `commenthol` ([geany-themes](https://github.com/geany/geany-themes)), licensed under GNU LGPL v2 or later.
- This Zed port is licensed under the **GNU Lesser General Public License v3.0 (LGPL-3.0)** — see [LICENSE](LICENSE).
