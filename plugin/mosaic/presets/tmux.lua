---@module "mosaic.presets.tmux"
---@author sravioli
---@license GNU-GPLv2

---tmux's default status line: one green strip with dark text, the left
---modules in square brackets, and `0:title*` tabs.

local mosaic = require "mosaic.api"

---Every module dark text on the strip colour (`style.colors[name]` or the
---module's `tint`, else green). Left modules sit in brackets;
---`style.separators` replaces them (`left` before, `right` after).
---@param  spec table module spec (content only)
---@param  ctx  table decorate context
---@return table
local function decorate(spec, ctx)
  local out = mosaic.copy(spec)
  out.padding = nil
  local c = spec.tint
  if c == nil then
    c = (ctx.style.colors or {})[ctx.name]
  end
  local strip = mosaic.palette.resolve(ctx.theme, c == nil and 3 or c)
  local text = mosaic.palette.pick(ctx, "text", "background")
  local seps = ctx.style.separators or {}
  local look = { bg = strip, fg = text }
  out.style = function()
    return look
  end
  local open, close = seps.left, seps.right
  if ctx.side == "left" then
    open, close = open or "[", close or "]"
  end
  out.sep = {
    enabled = true,
    value = { right = " " .. (open or ""), left = (close or "") .. " " },
    style = function()
      return look
    end,
  }
  return out
end

local DEFAULTS = {
  colors = { active = 3, hover = 11, inactive = 3, text = "background" },
  index = "number0",
  -- tmux flags activity after the name (`#`) instead of replacing the index.
  unseen = false,
}

---@param  ctx Mosaic.TabContext
---@return table[] segments
local function tab(ctx)
  local s = mosaic.palette.tab(ctx, DEFAULTS)
  -- tmux's window flags: `*` the current window, `#` activity.
  local flag = ctx.state == "active" and "*"
    or (ctx.unseen and (ctx.style or {}).unseen ~= false) and "#"
    or " "
  local head = s.index ~= "" and s.index .. ":" or ""
  local tail = s.index ~= "" and flag or ""
  local title = ctx.title(ctx.max_width - mosaic.width(s.left .. head .. tail .. " " .. s.right))
  return {
    { s.fill, s.text, s.left .. head },
    { s.fill, s.text, title .. tail .. " " .. s.right },
  }
end

---@param  ctx { theme: table, config: table, hover: boolean, style: table }
---@return table[] segments
local function new_tab(ctx)
  local s = mosaic.palette.tab(ctx, DEFAULTS)
  return { { s.fill, s.text, s.left .. s.label .. " " .. s.right } }
end

return {
  decorate = decorate,
  tabs = { format = tab, new_tab = new_tab },
  layout = {
    left = { "workspace", "mode", "leader", "zoomed" },
    right = { "notice", "hints", { "hostname", "clock" } },
  },
}
