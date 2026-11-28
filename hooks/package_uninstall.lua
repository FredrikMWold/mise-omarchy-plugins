local cmd = require("cmd")
local omarchy = require("omarchy_plugins")

function PLUGIN:PackageUninstall(ctx)
    local installed = omarchy.installed()
    for _, pkg in ipairs(ctx.packages) do
        cmd.exec('omarchy plugin remove "$ID" --yes', { env = { ID = omarchy.require_id(installed, pkg) } })
    end
end
