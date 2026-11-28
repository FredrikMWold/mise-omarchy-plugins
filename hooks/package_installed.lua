local omarchy = require("omarchy_plugins")

function PLUGIN:PackageInstalled(ctx)
    local installed = omarchy.installed()
    local results = {}
    for _, pkg in ipairs(ctx.packages) do
        local plugin = installed[omarchy.key(omarchy.url(pkg.name))]
        table.insert(results, {
            name = pkg.name,
            state = plugin and "installed" or "missing",
            version = plugin and plugin.version or nil,
        })
    end
    return { packages = results }
end
