---@module "mosaic.modules.badges"
---@author sravioli
---@license GNU-GPLv2

---How many other tabs have a badge (see `tabs.badges`); hidden at zero.
---One neutral glyph for all of them: the tabs show which badge each has.

local icons = require "mosaic.engine.icons"

local badges = require "mosaic.tabs.badges"

return function(window)
  local pending = badges.pending(window)
  if #pending == 0 then
    return { enabled = false }
  end
  return {
    enabled = true,
    cond = true,
    can_hide = true,
    padding = { left = 1 },
    icon = {
      enabled = true,
      value = icons.symbol "Badge.bell_outline",
      padding = { right = 1 },
    },
    text = { enabled = true, value = tostring(#pending) },
  }
end
