local cmd = require("cmd")
local omarchy = require("omarchy_plugins")

function PLUGIN:PackageUpgrade(ctx)
    local installed = omarchy.installed()
    local requested = {}
    for _, pkg in ipairs(ctx.packages) do
        local id, plugin = omarchy.require_id(installed, pkg)
        if ctx.dry_run then
            table.insert(requested, plugin)
        else
            cmd.exec('omarchy plugin update "$ID" --yes', { env = { ID = id } })
        end
    end
    if not ctx.dry_run then return end
    local outdated, unavailable = omarchy.outdated(requested, true)
    for _, plugin in ipairs(requested) do
        local id = plugin.id
        if unavailable[id] then
            print("WARNING " .. id .. " could not reach origin")
        elseif outdated[id] then
            print("would update " .. id)
        else
            print(id .. ": up to date")
        end
    end
end
