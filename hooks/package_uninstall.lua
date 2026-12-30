local cmd = require("cmd")
local omarchy = require("omarchy_plugins")

function PLUGIN:PackageUninstall(ctx)
    if ctx.dry_run then return end
    local installed = omarchy.installed()
    for _, pkg in ipairs(ctx.packages) do
        local id, plugin = omarchy.require_id(installed, pkg)
        cmd.exec([[
set -e
dir="$HOME/.config/omarchy/plugins/$ID"
if [ -L "$dir" ] || [ ! -d "$dir/.git" ] ||
   ! origin=$(git -C "$dir" remote get-url origin) || [ "$origin" != "$URL" ] ||
   ! dirty=$(git -C "$dir" status --porcelain) || [ -n "$dirty" ] ||
   ! local_only=$(git -C "$dir" rev-list -1 HEAD --branches --tags --not --remotes=origin) || [ -n "$local_only" ] ||
   ! stash=$(git -C "$dir" stash list) || [ -n "$stash" ]; then
    echo "Refusing to remove $ID: unpublished work or unverified checkout" >&2
    exit 1
fi
omarchy plugin remove "$ID" --yes
]], { env = { ID = id, URL = plugin.url } })
    end
end
