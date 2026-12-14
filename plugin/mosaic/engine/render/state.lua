---@module "mosaic.engine.render.state"
---@author sravioli
---@license GNU-GPLv2

---State of the frame being drawn, shared by the render modules. The
---renderer and its parts (resolve, decorate, cell, fit) all hang their
---functions on this one table, so they reach each other at call time.
---
---Status bar renderer: coordinates the left and right status bar sections and
---resolves module conditions, styles, padding, separators, and text content
---into `FormatItem` arrays consumable by WezTerm.
---
---The render cycle has two phases:
---  1. `init()` → `render_layout(left)` → `commit_left()`
---  2. `render_layout(right)` (budget-aware via `Mosaic.Budget`)

---@class Mosaic.Renderer.Width
---@field public used      integer Columns consumed so far in the current render pass.
---@field public available integer Columns available for the current render pass.

---@class Mosaic.Renderer
---@field public window?       Window                Active WezTerm window object.
---@field public pane?         Pane                  Active WezTerm pane object.
---@field public theme?        table                 Resolved colour scheme.
---@field public config?       table                 WezTerm config object.
---@field public width         Mosaic.Renderer.Width Column budget tracker.
---@field public default_style table                 Default style derived from theme foreground/background.
local M = {
  window = nil,
  pane = nil,
  theme = nil,
  config = nil,
  width = { used = 0, available = 0 },
  frame = {}, -- module specs resolved this frame, by name
}

return M
