# mosaic.wz [![Release](https://img.shields.io/github/v/release/sravioli/mosaic.wz?style=flat&label=Release&logo=github)](https://github.com/sravioli/mosaic.wz/releases/latest)

<!-- [![Awesome](https://awesome.re/mentioned-badge.svg)](https://github.com/michaelbrusegard/awesome-wezterm) -->

[![Tests](https://img.shields.io/github/actions/workflow/status/sravioli/mosaic.wz/tests.yaml?style=flat&label=Tests&logo=githubactions)](https://github.com/sravioli/mosaic.wz/actions/workflows/tests.yaml)
[![Lint](https://img.shields.io/github/actions/workflow/status/sravioli/mosaic.wz/lint.yaml?style=flat&label=Lint&logo=githubactions)](https://github.com/sravioli/mosaic.wz/actions/workflows/lint.yaml)
[![Coverage](https://img.shields.io/coverallsCoverage/github/sravioli/mosaic.wz?style=flat&label=Coverage&logo=coveralls)](https://coveralls.io/github/sravioli/mosaic.wz)
[![Code license](https://img.shields.io/badge/Code-GPL--2.0-blue?style=flat&logo=gnu)](../LICENSE)
[![Docs license](https://img.shields.io/badge/Docs-CC_BY--NC_4.0-blue?style=flat&logo=creativecommons)](../LICENSE-DOCS)

A status bar engine for [WezTerm](https://wezterm.org/).

You build the bar from modules, and mosaic fits them into the columns the tab
bar leaves free. Modules shrink to shorter variants, drop to icon-only,
truncate, or hide, instead of overflowing. Pick one of thirteen presets for a
working bar in two lines, or write your own modules: static tables or
functions called on every repaint, with conditions, styles, separators,
fitting strategies and per-module refresh caching, much like heirline.nvim
components.

[Quick start](#quick-start) · [Presets](#pick-a-preset) · [Tabs and notices](#tabs-and-notices) · [Documentation](#documentation) · [License](#license)

## Quick start

### Requirements

You need WezTerm [`20230320-124340-559cb7b0`](https://wezterm.org/config/lua/wezterm.plugin/require.html)
or newer and a [Nerd Font](https://www.nerdfonts.com/) (or WezTerm's
bundled Nerd Font Symbols fallback) for the presets' and modules' glyphs.

mosaic loads its plugin dependencies itself with `wezterm.plugin.require`;
local API modules on `package.path` take precedence over the remote ones.

| Plugin                                             | Used for                                        | Loaded                  |
| -------------------------------------------------- | ----------------------------------------------- | ----------------------- |
| [warp.wz](https://github.com/sravioli/warp.wz)     | Strings, widths, paths, tables, child processes | Always                  |
| [log.wz](https://github.com/sravioli/log.wz)       | Logging                                         | Always                  |
| [warden.wz](https://github.com/sravioli/warden.wz) | Option validation                               | Always                  |
| [ribbon.wz](https://github.com/sravioli/ribbon.wz) | Building formatted cells                        | Always                  |
| [sigil.wz](https://github.com/sravioli/sigil.wz)   | Icons of the built-in modules and presets       | When a layout names one |

Some built-in modules read the system. Each program runs only while its
module is in a layout, and never from the drawing itself:

| Program                                                                         | Module                  | Platform     | Notes                                                                                             |
| ------------------------------------------------------------------------------- | ----------------------- | ------------ | ------------------------------------------------------------------------------------------------- |
| `/proc` (no program)                                                            | `cpu`, `ram`, `network` | Linux        | Read directly.                                                                                    |
| `df`                                                                            | `disk`                  | Linux, macOS | Every 30 s.                                                                                       |
| `ps`, `vm_stat`, `sysctl`, `netstat`                                            | `cpu`, `ram`, `network` | macOS        | Fast commands only.                                                                               |
| [`playerctl`](https://github.com/altdesktop/playerctl), else systemd's `busctl` | `media`                 | Linux        | Either reads the players' MPRIS interface; with neither, `media` logs a warning and stays hidden. |
| `osascript`                                                                     | `media`                 | macOS        | Ships with macOS.                                                                                 |

`git` and `kube` run no program: they read `.git/HEAD` and the kubeconfig
file. On Windows the system modules and `media` hide themselves.

### Install and run

Put this in `wezterm.lua`:

```lua
local wezterm = require "wezterm"
local mosaic = wezterm.plugin.require "https://github.com/sravioli/mosaic.wz"
local config = wezterm.config_builder()

mosaic.setup { preset = "powerline" }
mosaic.apply_to_config(config)

return config
```

`apply_to_config` registers the `update-status` and `format-tab-title`
handlers, sets `tab_bar_at_bottom` from `position`, and draws the new-tab
button in the preset's style. In an existing config, keep its builder and
return; add the import, setup and `apply_to_config`. Open a window: the
workspace sits on the left, and directory, host, clock and battery on the
right.

## Pick a preset

Set `preset` to one of these names. The screenshots show [kanagawa-wave](https://github.com/kanagawa-community/wezterm) (dark) and [kanagawa-lotus](https://github.com/kanagawa-community/wezterm) (light), in Fira Code Nerd Font.

### `powerline`

Coloured pills on the left, a powerline gradient on the right, slanted numbered tabs.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/powerline.png">
  <img src="assets/presets/dark/powerline.png" alt="The powerline preset" width="1400">
</picture>

### `minimal`

Accent-coloured text on the bar background, no separators; plain numbered tabs.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/minimal.png">
  <img src="assets/presets/dark/minimal.png" alt="The minimal preset" width="1400">
</picture>

### `bubbles`

Every module and tab is a rounded pill.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/bubbles.png">
  <img src="assets/presets/dark/bubbles.png" alt="The bubbles preset" width="1400">
</picture>

### `slanted`

Every module and tab is a block with slanted edges (`/ … /`); the outermost modules stay flat against the window.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/slanted.png">
  <img src="assets/presets/dark/slanted.png" alt="The slanted preset" width="1400">
</picture>

### `slanted-inverted`

`slanted`, leaning the other way (`\ … \`).

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/slanted-inverted.png">
  <img src="assets/presets/dark/slanted-inverted.png" alt="The slanted-inverted preset" width="1400">
</picture>

### `blocks`

Flat blocks one column apart, with no separator glyphs.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/blocks.png">
  <img src="assets/presets/dark/blocks.png" alt="The blocks preset" width="1400">
</picture>

### `brackets`

Accent-coloured text in dim `[ ]` on the bar background, with ASCII separators.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/brackets.png">
  <img src="assets/presets/dark/brackets.png" alt="The brackets preset" width="1400">
</picture>

### `pure`

Dim text with each icon in its accent colour, no backgrounds or separator glyphs, as in the pure prompt.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/pure.png">
  <img src="assets/presets/dark/pure.png" alt="The pure preset" width="1400">
</picture>

### `rainbow`

Chained powerline segments, each in its module's colour, as in powerlevel10k's rainbow style and starship's pastel powerline.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/rainbow.png">
  <img src="assets/presets/dark/rainbow.png" alt="The rainbow preset" width="1400">
</picture>

### `airline`

The same chained segments in a gradient that fades toward the middle of the bar, as in vim-airline and lualine.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/airline.png">
  <img src="assets/presets/dark/airline.png" alt="The airline preset" width="1400">
</picture>

### `tmux`

tmux's default status line: dark text on a green strip, `[workspace]` on the left and `0:title*` tabs.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/tmux.png">
  <img src="assets/presets/dark/tmux.png" alt="The tmux preset" width="1400">
</picture>

### `split`

Two-tone flat modules, the icon on its colour and the text on a muted surface, as in catppuccin's tmux status modules.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/split.png">
  <img src="assets/presets/dark/split.png" alt="The split preset" width="1400">
</picture>

### `classic`

Every module in its colour on one shared surface, thin dividers inside a group and hard arrows at its ends, as in powerlevel10k's classic style.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/presets/light/classic.png">
  <img src="assets/presets/dark/classic.png" alt="The classic preset" width="1400">
</picture>

Each preset supplies a layout, styles every module and tab, and draws the
new-tab button to match. Presets are built only from the public API, so any
of them can be reproduced, or forked, in your own config.

### Mix presets

A group or a single module can take another preset's style. Give a layout
group a `preset` key, for a quiet `minimal` bar with its right group in
`powerline`:

```lua
mosaic.setup {
  preset = "minimal",
  layout = {
    left = { "workspace" },
    right = { "cpu", "ram", { "cwd", "hostname", "clock", "battery", preset = "powerline" } },
  },
}
```

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/showcase/light/mix-group.png">
  <img src="assets/showcase/dark/mix-group.png" alt="A minimal bar whose right group is drawn by powerline" width="1400">
</picture>

Or pick out single modules with `options[name].preset`, here two `bubbles`
pills on a `pure` bar:

```lua
mosaic.setup {
  preset = "pure",
  layout = { left = { "workspace" }, right = { "cwd", "cpu", "ram", "clock", "battery" } },
  options = { workspace = { preset = "bubbles" }, clock = { preset = "bubbles" } },
}
```

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/showcase/light/mix-module.png">
  <img src="assets/showcase/dark/mix-module.png" alt="A pure bar with the workspace and the clock as bubbles pills" width="1400">
</picture>

Only the modules' look changes; tabs and the layout stay the top-level
preset's. See [mixing presets](../docs/configuration.md#mixing-presets).

## Tabs and notices

Every preset draws the tabs too, and they can say what runs in them, who
needs you, and how far a build has got. These shots use `powerline` (the first
three with the status bar off); the scenes are in
`scripts/screenshot.wezterm.lua`.

### What runs where

Compose tab text from components. `process` shows the foreground program's
icon and name, so nvim, gitui, top and yazi each read at a glance:

```lua
tabs = { content = { "process", "cwd" } }
```

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/showcase/light/programs.png">
  <img src="assets/showcase/dark/programs.png" alt="Tabs showing nvim, gitui, top, yazi and fish with their icons" width="1400">
</picture>

### Colours by program, directory or host

Rules recolour and re-icon a tab by its process, directory, domain, title or
a user variable:

```lua
tabs = {
  content = { "icon", { "process", icon = false }, "cwd" },
  rules = {
    { match = { process = "nvim" }, style = { colors = { active = 3, inactive = 3 } }, icon = wezterm.nerdfonts.custom_vim },
    { match = { process = "top" }, style = { colors = { active = 2, inactive = 2 } }, icon = wezterm.nerdfonts.md_pulse },
    { match = { cwd = { pattern = "^/etc" } }, style = { colors = { active = 4, inactive = 4 } }, icon = wezterm.nerdfonts.md_cog },
  },
}
```

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/showcase/light/rules.png">
  <img src="assets/showcase/dark/rules.png" alt="Tabs coloured by rule: nvim green, top red, a shell in /etc yellow" width="1400">
</picture>

### Colour only the icon

`colors.icon` in a rule's style colours just the rule's icon, and the tab
keeps its state colours. Any component takes a `color` of its own the same
way, e.g. `{ "cwd", color = 4 }`:

```lua
rules = {
  { match = { process = "nvim" }, style = { colors = { icon = 3 } }, icon = wezterm.nerdfonts.custom_vim },
  { match = { process = "top" }, style = { colors = { icon = 2 } }, icon = wezterm.nerdfonts.md_pulse },
  { match = { cwd = { pattern = "^/etc" } }, style = { colors = { icon = 4 } }, icon = wezterm.nerdfonts.md_cog },
},
```

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/showcase/light/icons.png">
  <img src="assets/showcase/dark/icons.png" alt="Tabs with only their rule icons coloured: nvim green, top red, /etc yellow" width="1400">
</picture>

### Tabs that need you

Badges light up a tab on a bell, or when a script or an agent hook sets the
`badge` user variable (`working`, `waiting`, `done`). The `badges` module
counts them; `style.raw` draws it as plain coloured text beside the preset's
segments:

```lua
tabs = { badges = true },
layout = { right = { "badges", { "cwd", "hostname", "clock", "battery" } } },
style = { raw = { "badges" } },
```

```sh
printf '\e]1337;SetUserVar=badge=%s\a' "$(printf done | base64)"
```

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/showcase/light/badges.png">
  <img src="assets/showcase/dark/badges.png" alt="Tabs badged as working, waiting, done and rung, with a count on the right" width="1400">
</picture>

### Build progress

Programs that report progress (`OSC 9;4`, such as recent cargo and systemd, or your own
scripts) fill a circle in their tab, turn it into an alert on error, or show
an hourglass while the length is unknown. The `progress` module shows the
active pane's. Needs a WezTerm nightly build.

```lua
tabs = { content = { "title", "progress" } },
layout = { right = { "progress", { "cwd", "hostname", "clock", "battery" } } },
style = { raw = { "progress" } },
```

```sh
printf '\e]9;4;1;64\e\\'   # 64%; state 2 is an error, 3 indeterminate, 0 clears
```

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/showcase/light/progress.png">
  <img src="assets/showcase/dark/progress.png" alt="Tabs at 64%, an error at 80% and an indeterminate deploy, with 64% on the right" width="1400">
</picture>

### Notices

`mosaic.notify` shows a message for a while in the `notice` slot; put it in
the centre of the bar with `layout.center = { "notice" }`, and draw it plain
with `style.raw = { "notice" }`. Plugins that don't
depend on mosaic emit an event instead; this is how
[jetpack.wz](https://github.com/sravioli/jetpack.wz) reports its progress:

```lua
wezterm.emit("mosaic-notify", window, pane, "jetpack: updating kanagawa.wz 3/12", {
  seconds = 60,
  icon = wezterm.nerdfonts.md_sync,
})
mosaic.notify(window, "session saved", { seconds = 3 }) -- from your own config
```

<picture>
  <source media="(prefers-color-scheme: light)" srcset="assets/showcase/light/notice.png">
  <img src="assets/showcase/dark/notice.png" alt="A jetpack.wz progress notice in the centre of the bar" width="1400">
</picture>

See [Tabs](../docs/tabs.md) and
[Show a message for a while](../docs/usage.md#show-a-message-for-a-while)
for every option.

## Documentation

- [Usage](../docs/usage.md): customize without code, write modules, centre
  modules, per-window layouts, notices, editor support.
- [Tabs](../docs/tabs.md): format, compose, rules and badges.
- [Modules](../docs/modules.md): module fields and the built-in modules.
- [Integrations](../docs/integrations.md): modules shipped by other plugins,
  and how to write one.
- [Troubleshooting](../docs/troubleshooting.md)
- [Contributing](contributing.md): local checkout, checks, screenshots.

> [!NOTE]
> The full references are [`docs/configuration.md`](../docs/configuration.md)
> (every option) and [`docs/api.md`](../docs/api.md) (every function, generated
> from the LuaLS annotations).

## License

Code: [GNU GPL v2](../LICENSE). Documentation:
[CC BY-NC 4.0](../LICENSE-DOCS). Preserve existing attribution.
