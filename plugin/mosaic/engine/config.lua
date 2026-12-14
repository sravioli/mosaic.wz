---@module "mosaic.engine.config"
---@author sravioli
---@license GNU-GPLv2

---Option schema, preset resolution and the live options table.
---
---`M.live` keeps its identity across `setup()` calls: the renderer holds a
---reference to it and reads the current values on every frame.
---
---Invalid options never abort the WezTerm config: issues are logged and the
---offending top-level fields fall back to their defaults.

local deps = require "mosaic.engine.deps"
local log = require "mosaic.engine.logger"

local w = deps.warden

local M = {}

M.FITS = { "greedy", "balanced", "exhaustive" }

local function fn()
  return w.any():refine(function(v)
    return type(v) == "function"
  end, "Expected function")
end

-- A group: module names, and an optional `preset` that decorates them.
local group = w.table():refine(function(t)
  for k, v in pairs(t) do
    if k == "preset" then
      if type(v) ~= "string" or v == "" then
        return false
      end
    elseif type(k) ~= "number" or k < 1 or k > #t or k % 1 ~= 0 then
      return false
    elseif type(v) ~= "string" or v == "" then
      return false
    end
  end
  return true
end, "Expected an array of module names, with an optional preset")
local item = w.union { w.string():not_empty(), group }

-- A colour: `theme.ansi` 1-8, `theme.brights` 9-16, "foreground" /
-- "background", a colour string, or fun(theme): colour.
local color = w.union { w.integer(), w.string():not_empty(), fn() }
local edges = w.object({
  left = w.string():optional(),
  right = w.string():optional(),
  between = w.string():optional(), -- between modules inside a group
}):optional()

M.schema = w.object({
  enabled = w.boolean():default(true),
  position = w.enum({ "top", "bottom" }):default "bottom",
  flexible = w.boolean():default(true),
  fit = w.enum(M.FITS):default "balanced",
  preset = w.string():not_empty():optional(),
  -- A table, or fun(window, pane): table to choose one per window, workspace,
  -- domain or key table on every frame.
  layout = w.union({
    w.object {
      left = w.array(item):optional(),
      center = w.array(item):optional(),
      right = w.array(item):optional(),
    },
    fn(),
  }):optional(),
  -- Where `layout.center` sits (see mosaic.engine.center).
  center = w.object({
    anchor = w.enum({ "window", "free" }):optional(),
    overflow = w.enum({ "shift", "hide" }):optional(),
    margin = w.integer():optional(),
  }):optional(),
  -- A string value aliases another module name, e.g. `hints = "chord.hints"`.
  modules = w.map(w.string():not_empty(), w.union { w.table(), fn(), w.string():not_empty() })
    :optional(),
  -- Per-module options by name: merged into the module's spec every frame
  -- (icon, text, padding, cond, ...) and passed to integrations and
  -- built-ins that read their own keys.
  options = w.map(w.string():not_empty(), w.table()):optional(),
  -- Colours and separators the preset's decorator applies to every module
  -- that does not style itself.
  style = w.object({
    colors = w.map(w.string():not_empty(), color):optional(),
    separators = edges,
    -- Module names drawn plain: their colour on the bar background, no separators.
    raw = w.array(w.string():not_empty()):optional(),
    text = color:optional(), -- text on filled modules
    dim = color:optional(), -- muted text and glyphs
    gradient = w.object({
      base = color:optional(),
      stops = w.array(w.number()):optional(),
    }):optional(),
    -- Key table name (or "leader") -> style merged in while it is active.
    by_mode = w.map(w.string():not_empty(), w.table()):optional(),
  }):optional(),
  -- Another colour scheme's palette for the bar (its name, or a scheme table).
  scheme = w.union({ w.string():not_empty(), w.table() }):optional(),
  decorate = fn():optional(),
  tabs = w.union({
    w.literal(false),
    w.object {
      format = fn():optional(),
      title = fn():optional(),
      new_tab = fn():optional(),
      -- Tab text from components; a list, or `{ active, inactive }` lists.
      content = w.table():optional(),
      -- `{ match = {...}, style = {...}, icon = "" }`, applied in order.
      rules = w.array(w.object {
        match = w.table(), -- required: a rule without one would match every tab
        style = w.table():optional(),
        icon = w.union({ w.string(), w.literal(false) }):optional(),
      }):optional(),
      -- Badges for tabs that need you (bell, output, a user var).
      badges = w.union({ w.literal(true), w.table() }):optional(),
      -- Read by the presets' tab and new-tab drawing.
      style = w.object({
        colors = w.map(w.string():not_empty(), color):optional(),
        separators = edges,
        index = w.union({ w.enum { "number", "number0", "icon" }, w.literal(false), fn() })
          :optional(),
        padding = w.union({ w.integer(), w.table() }):optional(),
        unseen = w.union({ w.string(), w.literal(false) }):optional(),
        new_tab = w.string():optional(),
      }):optional(),
    },
  }):optional(),
}):unknown "warn"

-- luacheck: push ignore 631 (line is too long)

---@alias Mosaic.Module.ConditionChecker fun(window: Window, pane: Pane): boolean
---@alias Mosaic.Module.ValueProvider     fun(window: Window, pane: Pane): string

---Status bar configuration options.
---Covers layout, refresh cadence, and module styling.
---
---@class Mosaic.Options
---@field public enabled?  boolean                                Enable the status bar.
---@field public position? "top"|"bottom"                         Screen position of status bar.
---@field public preset?   string                                 Preset supplying the default layout and modules (`powerline`, `minimal`, `bubbles`, `slanted`, `slanted-inverted`, `blocks`, `brackets`, `pure`, `rainbow`, `airline`, `tmux`, `split`, `classic`).
---@field public flexible? boolean                                Allow the status bar to shrink when space is tight.
---@field public fit?      Mosaic.Options.Fit                     Strategy used to fit module groups into the available width.
---@field public layout?   Mosaic.Options.Layout|fun(window: Window, pane: Pane): Mosaic.Options.Layout                  Structural arrangement of status bar components.
---@field public modules?  Mosaic.Modules                 Collection of module-specific configurations.
---@field public tabs?     false|Mosaic.Options.Tabs      Tab styling; `false` leaves `format-tab-title` to you.
---@field public options?  table<string, Mosaic.Options.Module> Per-module options by name; integrations receive theirs too.
---@field public style?    Mosaic.Options.Style           Colours and separators the preset applies.
---@field public decorate? fun(spec: Mosaic.Module, ctx: table): Mosaic.Module Replace the preset's decorator.
---@field public scheme?   string|table                   Take the palette from another colour scheme; the bar keeps the active background.
---@field public center?   { anchor?: "window"|"free", overflow?: "shift"|"hide", margin?: integer } Where `layout.center` sits.
---
---`1`-`8` theme.ansi, `9`-`16` theme.brights, "foreground"/"background", a colour, or fun(theme).
---@alias Mosaic.Color integer|string|fun(theme: table): string
---
---@class Mosaic.Options.Style
---@field public colors?     table<string, Mosaic.Color>       Module colour by name.
---@field public separators? { left?: string, right?: string, between?: string } Glyphs before / after a module, and between a group's modules.
---@field public raw?        string[] Module names drawn plain: colour on the bar background, no separators.
---@field public text?       Mosaic.Color                      Text on filled modules (default "background").
---@field public dim?        Mosaic.Color                      Muted text and glyphs (default 9).
---@field public gradient?   { base?: Mosaic.Color, stops?: number[] } Powerline's right-side gradient.
---@field public by_mode?    table<string, Mosaic.Options.Style> Merged in while that key table (or "leader") is active.
---
---Merged into the module's spec each frame; other keys are read by the module.
---@class Mosaic.Options.Module
---@field public enabled?  boolean
---@field public cond?     boolean|Mosaic.Module.ConditionChecker
---@field public icon?     false|string|Mosaic.Module.Icon
---@field public text?     false|string|Mosaic.Module.Text
---@field public accent?   Mosaic.Color
---@field public padding?  number|{ left: number, right: number }
---@field public can_hide? boolean
---@field public priority? number
---@field public min_text? integer
---@field public style?    Mosaic.Module.Styler
---@field public sep?      Mosaic.Module.Sep
---@field public update?   number|{ interval?: number, key?: fun(window: Window, pane: Pane): any }|fun(window: Window, pane: Pane): any|false
---@field public fmt?      fun(text: string, window: Window, pane: Pane): string Formats the text and every variant.
---@field public preset?   string   Decorate this module with another preset's style.
---@field public format?   string   clock: strftime format.
---@field public variants? string[] clock: shorter strftime formats, longest first.
---@field public git_root? boolean  cwd: `false` shows the directory itself inside a repository.
---@field public home?     string   cwd/parent: replaces the home directory, e.g. "~".
---@field public aliases?  { pattern: string, replacement: string }[] cwd/parent: path rewrites, applied first.
---@field public max_length? integer cwd/parent/media: cut past this width.
---@field public full?     boolean  parent: the whole parent path.
---@field public icons?    table|false clock: hour glyphs (false: none); process/domain: glyph map.
---@field public icon_only? boolean process: the glyph without the name.
---@field public show_local? boolean domain: show the local domain too.
---@field public all?      boolean  battery: every battery.
---@field public time?     boolean  battery: time to empty / full.
---@field public levels?   table<integer, Mosaic.Color> battery: state colour at or below a charge.
---@field public charging? Mosaic.Color battery: state colour while charging or full.
---@field public error_color? Mosaic.Color progress: colour of an error state.
---@field public modes?    table<string, { text?: string, icon?: string|false, color?: Mosaic.Color }> mode: per key table.
---@field public interval? number   git/kube/media: seconds between reads.
---@field public detached? boolean  git: false hides a detached HEAD.
---@field public path?     string   kube: kubeconfig file.
---@field public namespace? boolean kube: false hides the namespace.
---@field public players?  string[] media: playerctl players.
---@field public paused?   boolean  media: show paused tracks too.
---
---Descriptor returned by `plugin/<plugin>/mosaic/<module>.lua`.
---@class Mosaic.Integration
---@field public api     integer                                     Must equal `mosaic.INTEGRATION_API`.
---@field public events? string[]                                    Events that refresh the bar.
---@field public new     fun(opts: table, mosaic: table): Mosaic.Module|function Build the module once per config evaluation.
---@field public notices? table<string, string|fun(window: Window, ...): string?> Event -> message shown with mosaic.notify.
---
---@class Mosaic.Options.Tabs
---@field public title?  fun(tab: table, max_cells: integer): string Title text; the preset draws the rest.
---@field public format? fun(ctx: Mosaic.TabContext): table[]       Whole cell as `{ bg, fg, text, attributes }` segments.
---@field public new_tab? fun(ctx: { theme: table, config: table, hover: boolean, state: string, style: table }): table[] New-tab button as segments.
---@field public style?  Mosaic.Options.Tabs.Style                 Look of the presets' tabs and new-tab button.
---@field public content? (string|table|fun(tab: table, ctx: Mosaic.TabContext): string?)[]|{ active?: table, inactive?: table } Tab text from components.
---@field public rules?  Mosaic.Options.Tabs.Rule[]                Per-tab style and icon, in order.
---@field public badges? true|Mosaic.Options.Tabs.Badges     Badges for tabs that need you.
---
---@alias Mosaic.Options.Tabs.Match string|{ pattern: string }|fun(value: string): boolean
---
---@class Mosaic.Options.Tabs.Rule
---@field public match  { domain?: Mosaic.Options.Tabs.Match, cwd?: Mosaic.Options.Tabs.Match, process?: Mosaic.Options.Tabs.Match, title?: Mosaic.Options.Tabs.Match, user_var?: { name: string, value?: Mosaic.Options.Tabs.Match } }
---@field public style? Mosaic.Options.Tabs.Style
---@field public icon?  string|false For the `icon` component.
---
---@class Mosaic.Options.Tabs.Badge
---@field public icon?   string
---@field public color?  Mosaic.Color
---@field public sticky? boolean Shown while set, not only until the tab is focused.
---
---@class Mosaic.Options.Tabs.Badges
---@field public var?    string                                  User var holding the state (default "badge").
---@field public states? table<string, Mosaic.Options.Tabs.Badge>
---@field public bell?   boolean|Mosaic.Options.Tabs.Badge
---@field public output? boolean|Mosaic.Options.Tabs.Badge
---
---@class Mosaic.Options.Notify
---@field public seconds? number        How long the message shows (default 3).
---@field public icon?    string|false
---@field public accent?  Mosaic.Color
---
---@class Mosaic.Options.Tabs.Style
---@field public colors?     table<string, Mosaic.Color>       `active`, `hover`, `inactive`, `text` (and `dim`, `head` where a preset reads them).
---@field public index?      "number"|"number0"|"icon"|false|fun(tab: table, ctx: Mosaic.TabContext): string
---@field public padding?    integer|{ left?: integer, right?: integer } Columns around the tab text.
---@field public unseen?     string|false                      Replaces the index on unseen output.
---@field public separators? { left?: string, right?: string } Tab edges.
---@field public new_tab?    string                            New-tab button label.
---
---
---Layout configuration for status bar sides.
---@class Mosaic.Options.Layout
---@field public left?  Mosaic.Options.Layout.Item[] List of module names for left-aligned section.
---@field public center? Mosaic.Options.Layout.Item[] Modules drawn in the centre of the bar.
---@field public right? Mosaic.Options.Layout.Item[] List of module names for right-aligned section.
---
---
---A module name, or a group of them; a group's `preset` decorates its modules.
---@alias Mosaic.Options.Layout.Item
---| (string | string[] | { [integer]: string, preset?: string })
---
---
---@alias Mosaic.Options.Fit
---| "balanced"   # Shrink every group module to its minimum before hiding any; redistribute leftover by priority (default).
---| "greedy"     # Left-to-right: each module takes the widest form that fits the remaining space.
---| "exhaustive" # Try every combination; keep the one preserving the most information (visible modules, then texts shown, then fraction of each text).
---
---
---@alias Mosaic.Modules
---| table<string, (Mosaic.Module|Mosaic.Module.Creator|string)>
---
---
---@alias Mosaic.Module.Creator
---| fun(window: Window, pane: Pane, theme, config): Mosaic.Module
---
---
---Configuration for one status bar module.
---@class Mosaic.Module
---@field public enabled?  boolean                                Enable this module.
---@field public accent?   string|integer                         Colour hint for the preset (ignored with `style`).
---@field public tint?     Mosaic.Color                           State colour: wins over `style.colors`, `accent` and position colours.
---@field public cond?     boolean|Mosaic.Module.ConditionChecker   Whether the module is visible.
---@field public icon?     Mosaic.Module.Icon             Icon displayed next to the text.
---@field public text?     Mosaic.Module.Text             Text displayed next to the icon.
---@field public sep?      Mosaic.Module.Sep              Separator displayed with the module.
---@field public style?    Mosaic.Module.Styler           Module style.
---@field public layout?   Mosaic.Module.Layout           Static or dynamic layout of the module.
---@field public can_hide? boolean                                Whether the module may be hidden.
---@field public priority? number                                 Group fitting: higher keeps extra width first and is hidden last (default 0; ties follow layout order).
---@field public min_text? integer                                Group fitting: minimum text columns for a trimmed form to be used (default 5).
---@field public padding?  number|{ left: number, right: number } Component padding.
---
---
---@class Mosaic.Module.Component
---@field public enabled? boolean                                    Whether the component is enabled.
---@field public value?   string|Mosaic.Module.ValueProvider       Component string value to display.
---@field public padding? number|{ left: number, right: number }     Component padding.
---@field public style?   Mosaic.Module.Styler               Component style.
---
---@class Mosaic.Module.Icon: Mosaic.Module.Component
---@field public position? "left"|"right"                         Icon position relative to the text.
---
---
---@class Mosaic.Module.Text: Mosaic.Module.Component
---@field public variants? (string|Mosaic.Module.ValueProvider)[] Group fitting: shorter alternatives to `value`, longest first.
---@field public trim?     boolean                                       Group fitting: allow truncating the text with an ellipsis (default true).
---
---
---@class Mosaic.Module.Sep : Mosaic.Module.Component
---@field public invert_bg_fg? boolean                          Invert the global background and foreground for separators.
---@field public value?        Mosaic.Module.Sep.Value
---
---
---@alias Mosaic.Module.Layout
---| string
---| table
---| Ribbon
---| fun(ctx: Mosaic.Module.LayoutContext): string|table|Ribbon
---
---@alias Mosaic.Module.LayoutContext
---| { layout: Ribbon.Api, theme: table, warp: Warp.Api, window: Window, pane: Pane }
---
---@alias Mosaic.Module.Styler
---| { bg?: string, fg?: string, attributes?: string|string[] }
---| fun(theme: table, parent_style?: { bg?: string, fg?: string, attributes?: string|string[] }): { bg?: string, fg?: string, attributes?: string|string[] }
---
---@alias Mosaic.Module.Sep.Value
---| string
---| { left: string, right: string }
---| (fun(window: Window, pane: Pane): string|{ left: string, right: string })

-- luacheck: pop

---@type Mosaic.Options
M.live = {
  enabled = true,
  position = "bottom",
  flexible = true,
  fit = "balanced",
  layout = { left = {}, center = {}, right = {} },
  tabs = {},
  options = {},
  modules = setmetatable({}, { __index = require "mosaic.modules" }),
}

local layout_failed = false

---The layout for `window`: the user's function's answer (sides it leaves
---out are empty), else the static layout. A failing function is logged once
---and the static layout used.
---@param  window table
---@param  pane   table
---@return { left: table, center: table, right: table }
function M.layout_for(window, pane)
  local live = M.live
  if not live.layout_fn then
    return live.layout
  end
  local ok, out = pcall(live.layout_fn, window, pane)
  if not ok or type(out) ~= "table" then
    if not ok and not layout_failed then
      layout_failed = true
      log:error("layout function failed: %s", tostring(out))
    end
    return live.layout
  end
  return { left = out.left or {}, center = out.center or {}, right = out.right or {} }
end

---The user's `options[name]`, or an empty table. Built-ins read their own
---keys from it each frame.
---@param  name string
---@return table
function M.option(name)
  local opts = M.live.options and M.live.options[name]
  return type(opts) == "table" and opts or {}
end

---Validate `opts`, dropping only the values that fail. warden copies just the
---tables along a dropped path, so module tables keep their identity.
---@param  opts table
---@return table valid  validated scalars (layout/modules are taken from `opts` as-is)
---@return table raw    `opts` without the dropped values
local function validate(opts)
  local result = M.schema:safe_parse(opts, { drop_invalid = true })
  local dropped = result.dropped or {}
  -- Kept for mosaic.doctor().
  M.issues = {}
  for _, list in ipairs { dropped, result.issues or {}, result.warnings or {} } do
    for _, issue in ipairs(list) do
      M.issues[#M.issues + 1] = ("[%s] %s"):format(issue.path_text or "?", issue.message or "?")
    end
  end
  if #dropped > 0 or not result.ok or #result.warnings > 0 then
    result:log()
  end
  if not result.ok then
    log:error "invalid mosaic options; using defaults"
    return M.schema:safe_parse({}).value, {}
  end
  return result.value, result.input or opts
end

---Load a preset by name.
---@param  name string
---@return table|nil
local function load_preset(name)
  if not name:match "^[%w_-]+$" then
    log:error("unknown preset %q", name)
    return nil
  end
  local ok, preset = pcall(require, "mosaic.presets." .. name)
  if not ok or type(preset) ~= "table" then
    log:error("unknown preset %q", name)
    return nil
  end
  return preset
end

local decorators = {}

---The decorator of preset `name`, for a module's `options[name].preset` or a
---group's `preset`. An unknown name is logged once per `setup` and gives nil.
---@param  name string
---@return function|nil
function M.decorator(name)
  local d = decorators[name]
  if d == nil then
    local preset = load_preset(name)
    d = preset and type(preset.decorate) == "function" and preset.decorate or false
    if not d then
      M.issues = M.issues or {}
      M.issues[#M.issues + 1] = ("[preset] unknown preset %q"):format(name)
    end
    decorators[name] = d
  end
  return d or nil
end

---Apply options to `M.live`. Safe to call on every config reload.
---
---Merge rule: the preset supplies `layout` and `modules`; `opts.modules[name]`
---replaces a module by name and `opts.layout` replaces the whole layout. Any
---other name falls back to the built-in module of that name.
---@param  opts? table
---@return Mosaic.Options live
function M.setup(opts)
  if opts ~= nil and type(opts) ~= "table" then
    log:error("setup() expects a table, got %s; using defaults", type(opts))
    opts = nil
  end
  local valid, raw = validate(opts or {})
  decorators = {}
  local preset = valid.preset and load_preset(valid.preset) or {}

  local live = M.live
  live.enabled = valid.enabled
  live.position = valid.position
  live.flexible = valid.flexible
  live.fit = valid.fit

  -- Uses `raw` (not the validated clone) so module tables keep their identity.
  local layout = raw.layout or preset.layout or {}
  -- A function layout is called per frame (`M.layout_for`); the preset's
  -- stands in for it when it fails or returns nothing.
  live.layout_fn = type(layout) == "function" and layout or nil
  if live.layout_fn then
    layout = preset.layout or {}
  end
  live.layout =
    { left = layout.left or {}, center = layout.center or {}, right = layout.right or {} }
  local center = raw.center or {}
  local defaults = require("mosaic.engine.center").DEFAULTS
  live.center = {
    anchor = center.anchor or defaults.anchor,
    overflow = center.overflow or defaults.overflow,
    margin = center.margin or defaults.margin,
  }

  -- `tabs = false` leaves tab formatting to the user; otherwise user fields
  -- override the preset's (minimal's without a preset, so the tab widths
  -- reach the budget instead of its estimate).
  if raw.tabs == false then
    live.tabs = false
  else
    local tabs = {}
    for k, v in pairs(preset.tabs or require("mosaic.presets.minimal").tabs) do
      tabs[k] = v
    end
    for k, v in pairs(raw.tabs or {}) do
      tabs[k] = v
    end
    live.tabs = tabs
  end

  local modules = live.modules
  for k in pairs(modules) do
    modules[k] = nil
  end
  for k, v in pairs(preset.modules or {}) do
    modules[k] = v
  end
  for k, v in pairs(raw.modules or {}) do
    modules[k] = v
  end
  -- Styling: the preset's decorator (minimal's without a preset), with the
  -- user's colours and separators layered over the preset's.
  live.decorate = raw.decorate or preset.decorate or require("mosaic.presets.minimal").decorate
  local pstyle, ustyle = preset.style or {}, raw.style or {}
  local style = { colors = {}, separators = {} }
  for _, part in ipairs { "colors", "separators" } do
    for k, v in pairs(pstyle[part] or {}) do
      style[part][k] = v
    end
    for k, v in pairs(ustyle[part] or {}) do
      style[part][k] = v
    end
  end
  for _, key in ipairs { "text", "dim", "gradient", "by_mode" } do
    if ustyle[key] ~= nil then
      style[key] = ustyle[key]
    else
      style[key] = pstyle[key]
    end
  end
  style.raw = {}
  for _, name in ipairs(ustyle.raw or {}) do
    style.raw[name] = true
  end
  live.style = style

  -- A new config evaluation (or setup call) ends timer chains started under
  -- the previous one, even when the module is no longer in the layout.
  local store = require "mosaic.engine.store"
  store.set("__mosaic:media:gen", (tonumber(store.value "__mosaic:media:gen") or 0) + 1)
  live.options = raw.options or {}
  live.scheme = raw.scheme
  require("mosaic.engine.integrations").configure(live.options)
  return live
end

return M
