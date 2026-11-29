-- Hyprland workspace layout adapter for explicit panel actions.
local M = {}

local layouts = { dwindle = true, master = true, scrolling = true, monocle = true }
function M.is_layout(layout) return layouts[layout] == true end

function M.set_layout(workspace, layout)
  if not M.is_layout(layout) then return false, "Unknown workspace layout" end
  local name = workspace and workspace.addressable_name
  if type(name) ~= "string" or name == "" then return false, "Workspace no longer exists" end

  -- Workspace rules refresh persistent monitor placement too. Preserve manual
  -- moves until reload, when confirmed display assignments can take precedence.
  for _, existing in ipairs(hl.get_workspaces()) do
    local monitor = existing.monitor
    if existing.is_persistent and monitor then
      hl.workspace_rule({ workspace = existing.addressable_name, monitor = monitor.name })
    end
  end
  hl.workspace_rule({ workspace = name, layout = layout })
  return true
end

return M
