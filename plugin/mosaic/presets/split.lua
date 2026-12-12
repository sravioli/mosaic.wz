---@module "mosaic.presets.split"
---@author sravioli
---@license GNU-GPLv2

---Two-tone flat modules: the icon on the module's colour, the text on a
---muted surface beside it, like catppuccin's tmux status modules.

local mosaic = require "mosaic.api"

---The icon cell in the module's colour, the text cell in the foreground
---colour on `style.dim` (bright black). A module without an icon is one
---cell in its colour. `style.separators` adds edges in the module's colour
---(`left` before, `right` after).
---@param  spec table module spec (content only)
---@param  ctx  table decorate context
---@return table
local function decorate(spec, ctx)
  local out = mosaic.pad_inside(spec)
  local accent = mosaic.palette.color(ctx, spec)
  local surface = mosaic.palette.pick(ctx, "dim", 9)
  local text = mosaic.palette.pick(ctx, "text", "background")
  local seps = ctx.style.separators or {}
  local split = out.icon and out.icon.enabled ~= false and out.text and out.text.enabled ~= false
  out.style = function()
    return { bg = accent, fg = text }
  end
  if split then
    -- One column of each cell's own colour on both sides of the seam.
    local icon, node = mosaic.copy(out.icon), mosaic.copy(out.text)
    local ip, tp = mosaic.copy(icon.padding), mosaic.copy(node.padding)
    if icon.position == "right" then
      tp.right, ip.left = math.max(tp.right, 1), math.max(ip.left, 1)
    else
      ip.right, tp.left = math.max(ip.right, 1), math.max(tp.left, 1)
    end
    icon.padding, node.padding = ip, tp
    out.icon = icon
    node.style = function(t, parent)
      return { bg = surface, fg = t.foreground, attributes = parent and parent.attributes }
    end
    out.text = node
  end
  out.sep = {
    enabled = true,
    -- The gap lives in the separator: module padding is drawn unstyled.
    value = { right = " " .. (seps.left or ""), left = seps.right },
    style = function(t, parent)
      return { bg = mosaic.palette.bar_bg(t, ctx.config), fg = parent.bg }
    end,
  }
  return out
end

local DEFAULTS = {
  colors = {
    active = 5,
    hover = 7,
    inactive = 9,
    text = "background",
    dim = 9,
    title = "foreground",
  },
}

---@param  ctx Mosaic.TabContext
---@return table[] segments
local function tab(ctx)
  local s = mosaic.palette.tab(ctx, DEFAULTS)
  local head = s.index ~= "" and " " .. s.index .. " " or ""
  local title = ctx.title(ctx.max_width - mosaic.width(" " .. s.left .. head .. "  " .. s.right))
  return {
    { s.bar, nil, " " },
    { s.bar, s.fill, s.left },
    { s.fill, s.text, head },
    { s.dim, s.title, " " .. title .. " " },
    { s.bar, s.dim, s.right },
  }
end

---@param  ctx { theme: table, config: table, hover: boolean, style: table }
---@return table[] segments
local function new_tab(ctx)
  local s = mosaic.palette.tab(ctx, DEFAULTS)
  return {
    { s.bar, nil, " " },
    { s.bar, s.fill, s.left },
    { s.fill, s.text, " " .. s.label .. " " },
    { s.bar, s.fill, s.right },
  }
end

return {
  decorate = decorate,
  tabs = { format = tab, new_tab = new_tab },
  layout = {
    left = { "mode", "leader", "workspace", "zoomed" },
    right = { "notice", "hints", { "cwd", "cpu", "ram", "clock", "battery" } },
  },
}
