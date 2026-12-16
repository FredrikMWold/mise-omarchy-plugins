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
| `mise bootstrap packages status` | reads the `origin` of each git checkout in `~/.config/omarchy/plugins` and compares it with `git ls-remote` |
| `mise bootstrap packages apply` | `omarchy plugin add <url> --enable --yes` for missing plugins, `omarchy plugin update <id> --yes` for outdated ones |
| `mise bootstrap packages upgrade` | `omarchy plugin update <id> --yes` |
| `mise bootstrap packages prune --manager omarchy-plugin` | `omarchy plugin remove <id> --yes`, only for plugins mise installed |

Version pins are not supported; the installed version is the checkout's short commit.

mise only knows installed and missing packages, so a plugin whose origin's default branch has
commits the checkout lacks is reported as missing, and a plain `mise bootstrap` updates it.
Remote lookups run in parallel, time out after 10 seconds, and are cached for 15 minutes in
`$XDG_CACHE_HOME/mise-omarchy-plugins`; an unreachable origin counts as up to date.

`upgrade --dry-run` bypasses the cache and warns about unreachable origins. A checkout
that already contains the remote HEAD, including one with extra local commits, is up to date.
