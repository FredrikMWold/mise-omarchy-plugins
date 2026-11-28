# mise-omarchy-plugins

A [mise bootstrap package manager plugin](https://mise.jdx.dev/bootstrap/packages/plugins.html)
that installs [Omarchy](https://omarchy.org) shell plugins with the `omarchy plugin` CLI.

```toml
[bootstrap.plugins]
omarchy-plugin = "https://github.com/FredrikMWold/mise-omarchy-plugins"

[bootstrap.packages]
"omarchy-plugin:FredrikMWold/omarchy-lunch" = "latest"   # owner/repo on GitHub
"omarchy-plugin:https://git.example.com/me/plugin.git" = "latest"
```

| mise command | Omarchy command |
| --- | --- |
| `mise bootstrap packages status` | reads the `origin` of each git checkout in `~/.config/omarchy/plugins` |
| `mise bootstrap packages apply` | `omarchy plugin add <url> --enable --yes` for missing plugins |
| `mise bootstrap packages upgrade` | `omarchy plugin update <id> --yes` |
| `mise bootstrap packages prune --manager omarchy-plugin` | `omarchy plugin remove <id> --yes`, only for plugins mise installed |

Version pins are not supported; the installed version is the checkout's short commit.
