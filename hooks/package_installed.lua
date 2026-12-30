local omarchy = require("omarchy_plugins")

-- mise only knows installed and missing, so a plugin behind its origin is
-- reported missing; PackageInstall then updates it instead of adding it.
function PLUGIN:PackageInstalled(ctx)
    local installed = omarchy.installed()
    local requested = {}
    for _, pkg in ipairs(ctx.packages) do
        local plugin = installed[omarchy.key(omarchy.url(pkg.name))]
        -- Prune supplies a recorded version, not a "latest" request.
        if plugin and pkg.version == nil then
            table.insert(requested, plugin)
        end
    end
    local outdated = omarchy.outdated(requested)
    local results = {}
    for _, pkg in ipairs(ctx.packages) do
        local plugin = installed[omarchy.key(omarchy.url(pkg.name))]
        local current = plugin and (pkg.version ~= nil or not outdated[plugin.id])
        table.insert(results, {
            name = pkg.name,
            state = current and "installed" or "missing",
            version = current and plugin.version or nil,
        })
    end
    return { packages = results }
end
