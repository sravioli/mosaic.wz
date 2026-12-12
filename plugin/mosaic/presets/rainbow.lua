---@module "mosaic.presets.rainbow"
---@author sravioli
---@license GNU-GPLv2

---Chained powerline segments, each in its module's colour, with arrows
---pointing away from the window edge on both sides (powerlevel10k's rainbow,
---starship's pastel powerline). `airline` chains the same shapes in a
---gradient that fades toward the middle of the bar, like vim-airline and
---lualine.

local mosaic = require "mosaic.api"

local sb = mosaic.icons().Sep.sb or {}

---@param  colour fun(ctx: table, i: integer): string the colour of the group's i-th module
---@return table preset
local function build(colour)
  ---Every module a filled segment. Left of the bar the arrow after a module
  ---runs into the next one's colour, right of it the arrow before a module
  ---runs out of the previous one's. `style.separators` replaces the arrows
  ---(`left`: before a right-side module, `right`: after a left-side one).
  ---@param  spec table module spec (content only)
  ---@param  ctx  table decorate context
  ---@return table
  local function decorate(spec, ctx)
    local out = mosaic.pad_inside(spec)
    local seps = ctx.style.separators or {}
    local bg = colour(ctx, ctx.index)
    local text = mosaic.palette.pick(ctx, "text", "background")
    out.style = function()
      return { bg = bg, fg = text }
    end
    local count = ctx.count or 1
    if ctx.side == "right" then
      local prev = ctx.index > 1 and colour(ctx, ctx.index - 1) or nil
      out.sep = {
        enabled = true,
        value = { right = seps.left or sb.right },
        style = function(t, parent)
          return { bg = prev or mosaic.palette.bar_bg(t, ctx.config), fg = parent.bg }
        end,
      }
    else
      local nxt = ctx.index < count and colour(ctx, ctx.index + 1) or nil
      out.sep = {
        enabled = true,
        value = { left = seps.right or sb.left },
        style = function(t, parent)
          return { bg = nxt or mosaic.palette.bar_bg(t, ctx.config), fg = parent.bg }
        end,
      }
    end
    return out
  end

  local defaults = {
    colors = { active = 5, hover = 7, inactive = 9, text = "background" },
    separators = { left = sb.left, right = sb.left },
  }

  ---@param  ctx Mosaic.TabContext
  ---@return table[] segments
  local function tab(ctx)
    local s = mosaic.palette.tab(ctx, defaults)
    local head = s.index ~= "" and s.index .. " " or ""
    local title = ctx.title(ctx.max_width - mosaic.width(s.left .. " " .. head .. " " .. s.right))
    return {
      { s.fill, s.bar, s.left },
      { s.fill, s.text, " " .. head .. title .. " " },
      { s.bar, s.fill, s.right },
    }
  end

  ---@param  ctx { theme: table, config: table, hover: boolean, style: table }
  ---@return table[] segments
  local function new_tab(ctx)
    local s = mosaic.palette.tab(ctx, defaults)
    return {
      { s.fill, s.bar, s.left },
      { s.fill, s.text, " " .. s.label .. " " },
      { s.bar, s.fill, s.right },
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
end

---The i-th module's own colour (`tint`, `style.colors`, its accent).
local function own(ctx, i)
  local names, specs = ctx.names or { ctx.name }, ctx.specs or {}
  local spec = specs[i] or {}
  return mosaic.palette.color({ theme = ctx.theme, style = ctx.style, name = names[i] }, spec)
end

---The i-th stop of a gradient that is brightest at the window edge, unless
---`tint` or `style.colors` gives the module its own colour.
local function faded(ctx, i)
  local names, specs = ctx.names or { ctx.name }, ctx.specs or {}
  local spec, name = specs[i] or {}, names[i]
  if spec.tint ~= nil then
    return mosaic.palette.resolve(ctx.theme, spec.tint)
  end
  local c = (ctx.style.colors or {})[name]
  if c ~= nil then
    return mosaic.palette.resolve(ctx.theme, c)
  end
  local count = ctx.count or 1
  local stops = mosaic.palette.stops(ctx.theme, count, ctx.style.gradient)
  return stops[ctx.side == "right" and count - i + 1 or i]
end

local preset = build(own)
-- Not a preset field: `airline` returns it.
preset.airline = build(faded)
return preset
