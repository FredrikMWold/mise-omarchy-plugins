local cmd = require("cmd")
local omarchy = require("omarchy_plugins")

function PLUGIN:PackageInstall(ctx)
    local installed = omarchy.installed()
    for _, pkg in ipairs(ctx.packages) do
        local url = omarchy.url(pkg.name)
        local plugin = installed[omarchy.key(url)]
        if plugin then
            if ctx.dry_run then
                print("would update " .. plugin.id)
            else
                cmd.exec('omarchy plugin update "$ID" --yes', { env = { ID = plugin.id } })
                print("updated " .. plugin.id)
            end
        elseif ctx.dry_run then
            print("would add " .. url)
        else
            -- The add can fail after cloning, such as when no shell is running to
            -- rescan, so success is judged by whether the plugin is now installed.
            local ok, err = pcall(cmd.exec, 'omarchy plugin add "$URL" --enable --yes', { env = { URL = url } })
            if not omarchy.installed()[omarchy.key(url)] then
                error("omarchy plugin add " .. url .. " failed: " .. tostring(err))
            end
            if ok then
                print("added " .. url)
            else
                print("added " .. url .. ", but enabling it failed: " .. tostring(err))
            end
        end
    end
end
