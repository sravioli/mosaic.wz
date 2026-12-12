---@module "mosaic.presets.classic"
---@author sravioli
---@license GNU-GPLv2

---powerlevel10k's classic style: every module in its accent colour on one
---shared surface, thin dividers inside a group and hard arrows at its ends.

local mosaic = require "mosaic.api"
local wezterm = require "wezterm"

local Sep = mosaic.icons().Sep
local hard, soft = Sep.sb or {}, Sep.soft or {}

---The shared surface: the bar a step lighter (dark bars) or darker (light
---bars), so accent text keeps its contrast on both.
---@param  theme  table
---@param  config table|nil
---@return string
local function surface(theme, config)
  local bar = wezterm.color.parse(mosaic.palette.bar_bg(theme, config) or theme.background)
  local _, _, l = bar:hsla()
  return tostring(l < 0.5 and bar:lighten(0.12) or bar:darken(0.12))
end

---Each module's colour as text on `style.dim` (default: the bar, a step
---lighter or darker). A group opens
---(right side) or closes (left side) with a hard arrow against the bar, and
---its modules are split by thin dividers. `style.separators` replaces the
---hard arrows (`left`: before a right-side group, `right`: after a left-side
---one); `style.separators.between` the dividers.
---@param  spec table module spec (content only)
---@param  ctx  table decorate context
---@return table
local function decorate(spec, ctx)
  local out = mosaic.pad_inside(spec)
  local fg = mosaic.palette.color(ctx, spec)
  local fill = mosaic.palette.pick(ctx, "dim", function(t)
    return surface(t, ctx.config)
  end)
  local seps = ctx.style.separators or {}
  out.style = function()
    return { bg = fill, fg = fg }
  end
  local edge, glyph
  if ctx.side == "right" then
    edge = ctx.index == 1
    glyph = edge and (seps.left or hard.right) or (seps.between and "" or soft.right)
    out.sep = { enabled = true, value = { right = glyph } }
  else
    edge = ctx.index == (ctx.count or 1)
    glyph = edge and (seps.right or hard.left) or (seps.between and "" or soft.left)
    out.sep = { enabled = true, value = { left = glyph } }
  end
  out.sep.style = function(t, parent)
    if edge then
      return { bg = mosaic.palette.bar_bg(t, ctx.config), fg = parent.bg }
    end
    return { bg = parent.bg, fg = t.foreground }
  end
  return out
end

---The tab look; `fill` is the text colour here, every tab sits on `dim`.
---@param  ctx table tab or new-tab context
---@return table
local function look(ctx)
  return mosaic.palette.tab(ctx, {
    colors = {
      active = 5,
      hover = 7,
      inactive = "foreground",
      dim = function(t)
        return surface(t, ctx.config)
      end,
    },
    separators = { left = hard.left, right = hard.left },
  })
end

---@param  ctx Mosaic.TabContext
---@return table[] segments
local function tab(ctx)
  local s = look(ctx)
  local head = s.index ~= "" and s.index .. " " or ""
  local title = ctx.title(ctx.max_width - mosaic.width(s.left .. " " .. head .. " " .. s.right))
  return {
    { s.dim, s.bar, s.left },
    { s.dim, s.fill, " " .. head .. title .. " " },
    { s.bar, s.dim, s.right },
  }
end

---@param  ctx { theme: table, config: table, hover: boolean, style: table }
---@return table[] segments
local function new_tab(ctx)
  local s = look(ctx)
  return {
    { s.dim, s.bar, s.left },
    { s.dim, s.fill, " " .. s.label .. " " },
    { s.bar, s.dim, s.right },
  }
end

return {
  decorate = decorate,
  tabs = { format = tab, new_tab = new_tab },
  layout = {
    left = { { "mode", "leader", "workspace", "zoomed" } },
    right = { "notice", "hints", { "cwd", "cpu", "ram", "clock", "battery" } },
  },
}
