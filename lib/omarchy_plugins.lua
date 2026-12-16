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
            plugins[M.key(url)] = { id = id, url = url, version = rev ~= "" and rev or nil }
        end
    end
    return plugins
end

-- Returns the ids of the given installed plugins whose origin's default branch
-- has commits the checkout lacks, mapped to that branch's short commit. Lookups
-- are cached for 15 minutes; a plugin whose origin can't be reached counts as current.
-- Fresh checks bypass the cache and return unreachable ids separately.
function M.outdated(plugins, fresh)
    local lines = {}
    local unavailable = {}
    for _, plugin in ipairs(plugins) do
        table.insert(lines, plugin.id .. "\t" .. plugin.url)
        if fresh then unavailable[plugin.id] = true end
    end
    if #lines == 0 then
        return {}, unavailable
    end
    local output = cmd.exec([[
cache="${XDG_CACHE_HOME:-$HOME/.cache}/mise-omarchy-plugins"
[ -n "$FRESH" ] || mkdir -p "$cache"
tab=$(printf '\t')
printf '%s\n' "$PLUGINS" | {
  while IFS="$tab" read -r id url; do
    case "$url" in -*|"") continue ;; esac
    (
      file="$cache/$(printf '%s' "$url" | sha256sum | cut -c1-32)"
      if [ -n "$FRESH" ] || [ -z "$(find "$file" -mmin -15 2>/dev/null)" ]; then
        sha=$(GIT_TERMINAL_PROMPT=0 timeout 10 git ls-remote "$url" HEAD 2>/dev/null | cut -f1)
        if [ -z "$FRESH" ] && [ -n "$sha" ]; then
          printf '%s\n' "$sha" >"$file.$$" && mv "$file.$$" "$file"
        fi
      fi
      if [ -z "$FRESH" ]; then
        [ -s "$file" ] || exit 0
        read -r sha <"$file"
      fi
      [ -n "$sha" ] || exit 0
      if git -C "$HOME/.config/omarchy/plugins/$id" merge-base --is-ancestor "$sha" HEAD 2>/dev/null; then
        sha=current
      fi
      printf '%s\t%.7s\n' "$id" "$sha"
    ) &
  done
  wait
}
]], { env = { PLUGINS = table.concat(lines, "\n"), FRESH = fresh and "1" or "" } })
    local outdated = {}
    for line in output:gmatch("[^\n]+") do
        local id, sha = line:match("^([^\t]+)\t(.+)$")
        if id then
            unavailable[id] = nil
            if sha ~= "current" then outdated[id] = sha end
        end
    end
    return outdated, unavailable
end

function M.require_id(installed, pkg)
    local plugin = installed[M.key(M.url(pkg.name))]
    if not plugin then
        error("Omarchy plugin " .. pkg.name .. " is not installed")
    end
    return plugin.id, plugin
end

return M
