local cmd = require("cmd")

local M = {}

-- Accepts owner/repo (GitHub) or a full git URL, and returns the URL to clone.
function M.url(name)
    if name:match("^[%w._-]+/[%w._-]+$") then
        return "https://github.com/" .. name .. ".git"
    end
    return name
end

-- Compares git URLs regardless of scheme, credentials, .git suffix or case.
function M.key(url)
    local key = url:lower()
    key = key:gsub("^%a[%w+.-]*://", "")
    key = key:gsub("^[^@/]*@", "")
    key = key:gsub("^([^/:]+):", "%1/")
    key = key:gsub("/+$", "")
    key = key:gsub("%.git$", "")
    return key
end

-- Maps each installed git-managed plugin's origin to its id and revision.
function M.installed()
    local output = cmd.exec([[
dir="$HOME/.config/omarchy/plugins"
[ -d "$dir" ] || exit 0
for plugin in "$dir"/*/; do
  [ -d "$plugin.git" ] || continue
  url=$(git -C "$plugin" remote get-url origin 2>/dev/null) || continue
  rev=$(git -C "$plugin" rev-parse --short HEAD 2>/dev/null) || rev=
  printf '%s\t%s\t%s\n' "$(basename "$plugin")" "$url" "$rev"
done
]])
    local plugins = {}
    for line in output:gmatch("[^\n]+") do
        local id, url, rev = line:match("^([^\t]+)\t([^\t]+)\t([^\t]*)$")
        if id then
            plugins[M.key(url)] = { id = id, version = rev ~= "" and rev or nil }
        end
    end
    return plugins
end

function M.require_id(installed, pkg)
    local plugin = installed[M.key(M.url(pkg.name))]
    if not plugin then
        error("Omarchy plugin " .. pkg.name .. " is not installed")
    end
    return plugin.id
end

return M
