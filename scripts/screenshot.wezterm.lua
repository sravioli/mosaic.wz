-- Minimal WezTerm config for `scripts/screenshots.sh`: one small window with
-- the bar of the preset named by $MOSAIC_PRESET, in the kanagawa scheme named
-- by $MOSAIC_KANAGAWA ("wave" dark, "lotus" light) of the kanagawa plugin
-- (https://github.com/kanagawa-community/wezterm). Settings come from the
-- environment so the script stays the only place that knows the defaults.
local wezterm = require "wezterm"

local repo = assert(os.getenv "MOSAIC_REPO", "MOSAIC_REPO is not set")
local cwd = os.getenv "MOSAIC_CWD" or wezterm.home_dir -- a short path leaves room for the modules
for _, name in ipairs { "warp", "warden", "sigil" } do
  local base = repo .. "/../" .. name .. ".wz/plugin/"
  package.path = base .. "?.lua;" .. base .. "?/init.lua;" .. package.path
end
package.path = repo .. "/plugin/?.lua;" .. repo .. "/plugin/?/init.lua;" .. package.path

local kanagawa = wezterm.plugin.require "https://github.com/kanagawa-community/wezterm"

local mosaic = require "mosaic.api"

-- ── Showcase scenes ($MOSAIC_SCENE): tab and status features in a live
-- session. Each one gives extra setup options and opens its own tabs.

---A shell command that runs `cmd`, then idles so the tab stays open.
local function sh(cmd)
  return { "sh", "-c", cmd .. "; exec sleep 600" }
end
---Sets the `badge` user var, as an agent hook or a script would.
local function badge(state)
  -- After a pause: `spawn_tab` focuses each new tab, which clears a done badge.
  return sh(
    ("sleep 2; printf '\\033]1337;SetUserVar=badge=%%s\\007' \"$(printf %s | base64)\""):format(
      state
    )
  )
end
---Reports progress (OSC 9;4): state 1 normal, 2 error, 3 indeterminate.
local function progress(state, value)
  return sh(("printf '\\033]9;4;%d;%d\\033\\\\'"):format(state, value or 0))
end

local repo_cwd = repo
local scenes = {
  -- Process icons and names from the running programs.
  programs = {
    opts = { enabled = false, tabs = { content = { "process", "cwd" } } },
    tabs = {
      { args = { "nvim", "README.md" }, cwd = repo_cwd },
      { args = { "gitui" }, cwd = repo_cwd },
      { args = { "top" } },
      { args = { "yazi" } },
      {},
    },
  },
  -- Tabs recoloured and re-iconed by what runs in them.
  rules = {
    opts = {
      enabled = false,
      tabs = {
        content = { "icon", { "process", icon = false }, "cwd" },
        rules = {
          {
            match = { process = "nvim" },
            style = { colors = { active = 3, inactive = 3 } },
            icon = wezterm.nerdfonts.custom_vim,
          },
          {
            match = { process = "top" },
            style = { colors = { active = 2, inactive = 2 } },
            icon = wezterm.nerdfonts.md_pulse,
          },
          {
            match = { cwd = { pattern = "^/etc" } },
            style = { colors = { active = 4, inactive = 4 } },
            icon = wezterm.nerdfonts.md_cog,
          },
        },
      },
    },
    tabs = {
      { args = { "nvim", "README.md" }, cwd = repo_cwd },
      { args = { "top" } },
      { cwd = "/etc" },
      {},
    },
  },
  -- The same rules, colouring only the icon: the tabs keep their state colours.
  icons = {
    opts = {
      enabled = false,
      tabs = {
        content = { "icon", { "process", icon = false }, "cwd" },
        rules = {
          {
            match = { process = "nvim" },
            style = { colors = { icon = 3 } },
            icon = wezterm.nerdfonts.custom_vim,
          },
          {
            match = { process = "top" },
            style = { colors = { icon = 2 } },
            icon = wezterm.nerdfonts.md_pulse,
          },
          {
            match = { cwd = { pattern = "^/etc" } },
            style = { colors = { icon = 4 } },
            icon = wezterm.nerdfonts.md_cog,
          },
        },
      },
    },
    tabs = {
      { args = { "nvim", "README.md" }, cwd = repo_cwd },
      { args = { "top" } },
      { cwd = "/etc" },
      {},
    },
  },
  -- Tabs that need you: an agent at work, one waiting, one done, a bell.
  badges = {
    opts = { tabs = { badges = true }, style = { raw = { "badges" } } },
    layout_right = { "badges" },
    tabs = {
      { title = "shell" },
      { title = "agent", args = badge "working" },
      { title = "review", args = badge "waiting" },
      { title = "tests", args = badge "done" },
      { title = "build", args = sh "sleep 2; printf '\\a'" },
    },
  },
  -- Build progress reported by the programs, per tab and for the active pane.
  progress = {
    opts = { tabs = { content = { "title", "progress" } }, style = { raw = { "progress" } } },
    layout_right = { "progress" },
    tabs = {
      { title = "build", args = progress(1, 64) },
      { title = "tests", args = progress(2, 80) },
      { title = "deploy", args = progress(3) },
      { title = "shell" },
    },
  },
  -- Mixing presets: a quiet bar with one group in powerline.
  ["mix-group"] = {
    opts = { preset = "minimal" },
    layout = {
      left = { "workspace" },
      right = { "cpu", "ram", { "cwd", "hostname", "clock", "battery", preset = "powerline" } },
    },
    tabs = { { title = "mosaic" }, { title = "notes" }, { title = "build" } },
  },
  -- Mixing presets: pure, with two modules picked out as bubbles.
  ["mix-module"] = {
    opts = {
      preset = "pure",
      options = { workspace = { preset = "bubbles" }, clock = { preset = "bubbles" } },
    },
    layout = { left = { "workspace" }, right = { "cwd", "cpu", "ram", "clock", "battery" } },
    tabs = { { title = "mosaic" }, { title = "notes" }, { title = "build" } },
  },
  -- A plugin's progress in the notice slot, sent the way jetpack.wz sends it,
  -- in the centre of the bar.
  notice = {
    opts = { style = { raw = { "notice" } } },
    layout = {
      left = { "workspace" },
      center = { "notice" },
      right = { { "cwd", "hostname", "clock", "battery" } },
    },
    tabs = { { title = "mosaic" }, { title = "notes" }, { title = "build" } },
    emit = {
      "jetpack: updating kanagawa.wz 3/12",
      { seconds = 120, icon = wezterm.nerdfonts.md_sync },
    },
  },
}

local scene = os.getenv "MOSAIC_SCENE"
scene = scene and assert(scenes[scene], "unknown scene " .. scene)
local opts = { preset = assert(os.getenv "MOSAIC_PRESET"), position = "top" }
for k, v in pairs(scene and scene.opts or {}) do
  opts[k] = v
end
if scene and scene.layout then
  opts.layout = scene.layout
elseif scene and scene.layout_right then
  -- The preset's layout, with the scene's modules first on the right.
  local layout = require("mosaic.presets." .. opts.preset).layout
  local right = {}
  for _, name in ipairs(scene.layout_right) do
    right[#right + 1] = name
  end
  for _, item in ipairs(layout.right or {}) do
    right[#right + 1] = item
  end
  opts.layout = { left = layout.left, right = right }
end
mosaic.setup(opts)

-- The cpu module shows `--%` until it has two samples, and an idle window
-- redraws rarely: take the first one now, while the config loads.
require("mosaic.engine.system").cpu()

local config = wezterm.config_builder()
-- A Nerd Font first, so glyphs (tab numbers, icons) take its size, not the
-- fallback font's.
config.font = wezterm.font_with_fallback {
  os.getenv "MOSAIC_FONT" or "FiraCode Nerd Font",
  "Symbols Nerd Font",
}
config.font_size = tonumber(os.getenv "MOSAIC_FONT_SIZE") or 16
config.initial_cols = tonumber(os.getenv "MOSAIC_COLS") or 140
-- The bar plus some rows (one, unless a scene runs full-screen programs); the
-- script keeps only the bar.
config.initial_rows = tonumber(os.getenv "MOSAIC_ROWS") or 1
config.enable_wayland = false -- KDE ignores `window_decorations = "NONE"` on Wayland
config.window_decorations = "NONE"
config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
config.enable_scroll_bar = false
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = false
config.tab_max_width = 24
config.check_for_updates = false
-- The scheme first: mosaic draws the new-tab button in the scheme set when it
-- is applied.
kanagawa.apply_to_config(config, { scheme = os.getenv "MOSAIC_KANAGAWA" or "wave" })
mosaic.apply_to_config(config)

wezterm.on("gui-startup", function()
  local mux = wezterm.mux
  if scene then
    local first = scene.tabs[1]
    local tab, _, window = mux.spawn_window { cwd = first.cwd or cwd, args = first.args }
    if first.title then
      tab:set_title(first.title)
    end
    for i = 2, #scene.tabs do
      local spec = scene.tabs[i]
      local t = window:spawn_tab { cwd = spec.cwd or cwd, args = spec.args }
      if spec.title then
        t:set_title(spec.title)
      end
    end
    window:tabs()[1]:activate()
    if scene.emit then
      -- A plugin that does not depend on mosaic: the event, not mosaic.notify.
      wezterm.time.call_after(1, function()
        local gui = window:gui_window()
        wezterm.emit("mosaic-notify", gui, gui:active_pane(), scene.emit[1], scene.emit[2])
      end)
    end
    return
  end
  -- Three tabs, so the preset's active, inactive and hover looks all show.
  local tab, _, window = mux.spawn_window { cwd = cwd }
  tab:set_title "mosaic"
  for _, title in ipairs { "notes", "build" } do
    local t = window:spawn_tab { cwd = cwd }
    t:set_title(title)
  end
  window:tabs()[1]:activate()
end)

return config
