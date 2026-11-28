local cmd = require("cmd")
local omarchy = require("omarchy_plugins")

function PLUGIN:PackageUpgrade(ctx)
    local installed = omarchy.installed()
    for _, pkg in ipairs(ctx.packages) do
        local id = omarchy.require_id(installed, pkg)
        if ctx.dry_run then
            print("would update " .. id)
        else
            cmd.exec('omarchy plugin update "$ID" --yes', { env = { ID = id } })
        end
    end
end
