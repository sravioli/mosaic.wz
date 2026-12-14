---@module "mosaic.engine.conditions"
---@author sravioli
---@license GNU-GPLv2

-- luacheck: push ignore 631 (line is too long)

---Boolean condition functions for status bar visibility and key-table state.
---
---Provides composable logical combinators (`all`, `any`, `not_`) and concrete
---predicates for leader key state, active mode (key table), and workspace
---presence.
---
---@alias Mosaic.Conditions.Predicate  fun(window: table, pane: table): boolean
---@alias Mosaic.Conditions.Combinator fun(...: Mosaic.Conditions.Predicate): Mosaic.Conditions.Predicate
---@alias Mosaic.Conditions.Negator    fun(condition: Mosaic.Conditions.Predicate): Mosaic.Conditions.Predicate
---@alias Mosaic.Conditions.Evaluator  fun(cond: any, window: table, pane: table): any
---
---@class Mosaic.Conditions
---@field public always               Mosaic.Conditions.Predicate  Always returns true.
---@field public never                Mosaic.Conditions.Predicate  Always returns false.
---@field public all                  Mosaic.Conditions.Combinator Combine conditions with logical AND.
---@field public any                  Mosaic.Conditions.Combinator Combine conditions with logical OR.
---@field public not_                 Mosaic.Conditions.Negator    Invert a condition.
---@field public mode_active          Mosaic.Conditions.Predicate  True if a key table is active.
---@field public mode_inactive        Mosaic.Conditions.Predicate  True if no key table is active.
---@field public has_workspace        Mosaic.Conditions.Predicate  True if workspace name is non-empty.
---@field public is_default_workspace Mosaic.Conditions.Predicate  True if workspace name is empty.
---@field public leader_active        Mosaic.Conditions.Predicate  True if leader key is active.
---@field public leader_inactive      Mosaic.Conditions.Predicate  True if leader key is inactive.
---@field public predicate            Mosaic.Conditions.Evaluator  Evaluate a function condition or return the value directly.
local M = {}

-- luacheck: pop

---Key table and leader of the frame being drawn for `window`, or nil
---outside a frame: each window call can wait on the GUI thread.
---@param  window table
---@return { key_table: string|nil, leader: boolean|nil }|nil
local function frame(window)
  local state = require "mosaic.engine.render.state"
  return state.window == window and state.modes or nil
end

---Name of the active key table: the frame's saved value, else asked of the
---window.
---@param  window table
---@return string|nil
M.key_table = function(window)
  local f = frame(window)
  if f then
    return f.key_table
  end
  return window:active_key_table()
end

---Return true unconditionally.
---
---@return boolean
M.always = function()
  return true
end

---Return false unconditionally.
---
---@return boolean
M.never = function()
  return false
end

---Combine conditions with logical AND.
---
---@param ... fun(window: table, pane: table): boolean List of condition functions.
---@return fun(window: table, pane: table): boolean logic_gate Function returning true if all conditions pass.
M.all = function(...)
  local conditions = { ... }
  return function(window, pane)
    for _, condition in ipairs(conditions) do
      if not condition(window, pane) then
        return false
      end
    end
    return true
  end
end

---Combine conditions with logical OR.
---
---@param ... fun(window: table, pane: table): boolean List of condition functions.
---@return fun(window: table, pane: table): boolean logic_gate Function returning true if any condition passes.
M.any = function(...)
  local conditions = { ... }
  return function(window, pane)
    for _, condition in ipairs(conditions) do
      if condition(window, pane) then
        return true
      end
    end
    return false
  end
end

---Invert a condition result.
---
---@param condition fun(window: table, pane: table): boolean Condition to invert.
---@return fun(window: table, pane: table): boolean logic_gate Function returning the inverse result.
M.not_ = function(condition)
  return function(window, pane)
    return not condition(window, pane)
  end
end

---Check whether any key table is active.
---
---@param window table WezTerm window object.
---@param _ any Unused pane parameter.
---@return boolean active True if a key table is active.
M.mode_active = function(window, _)
  return M.key_table(window) ~= nil
end

---Check whether no key table is active.
---
---@param window table WezTerm window object.
---@param _ any Unused pane parameter.
---@return boolean inactive True if no key table is active.
M.mode_inactive = function(window, _)
  return M.key_table(window) == nil
end

---Check whether no key hints are showing: no key table and no leader.
---
---@param window table WezTerm window object.
---@param _ any Unused pane parameter.
---@return boolean idle True when neither a key table nor the leader is active.
M.hints_inactive = function(window, _)
  local f = frame(window)
  if f then
    return f.key_table == nil and f.leader ~= true
  end
  return window:active_key_table() == nil and window:leader_is_active() ~= true
end

---Name of the default workspace: `config.default_workspace`, else WezTerm's
---`"default"`. Reads the config the renderer already fetched this frame.
---@return string
local function default_workspace()
  local cfg = require("mosaic.engine.render.state").config
  return (cfg and cfg.default_workspace) or "default"
end

---Check whether the active workspace name is not empty.
---
---@param window table WezTerm window object.
---@param _ any Unused pane parameter.
---@return boolean active True if a workspace is active.
M.has_workspace = function(window, _)
  return window:active_workspace() ~= ""
end

---Check whether the active workspace is the default one.
---
---@param window table WezTerm window object.
---@param _ any Unused pane parameter.
---@return boolean default True if the default workspace is active.
M.is_default_workspace = function(window, _)
  return window:active_workspace() == default_workspace()
end

---Check whether the leader key is active.
---
---@param window table WezTerm window object.
---@param _ any Unused pane parameter.
---@return boolean active True if leader is active.
M.leader_active = function(window, _)
  local f = frame(window)
  if f then
    return f.leader == true
  end
  return window:leader_is_active() == true
end

---Check whether the leader key is inactive.
---
---@param window table WezTerm window object.
---@param _ any Unused pane parameter.
---@return boolean inactive True if leader is inactive.
M.leader_inactive = function(window, _)
  local f = frame(window)
  if f then
    return f.leader == false
  end
  return window:leader_is_active() == false
end

---Evaluate a function condition, or return a static value as-is.
---
---@param cond any Function to evaluate or static boolean value.
---@param window table WezTerm window object.
---@param pane table WezTerm pane object.
---@return any result Result of function evaluation or raw value.
M.predicate = function(cond, window, pane)
  if type(cond) == "function" then
    return cond(window, pane)
  end
  return cond
end

return M
