freetar only works at the root of a domain (upstream templates hardcode absolute URLs), so install it on a dedicated domain or subdomain with path `/`.

By default tab data is fetched through the public freetar proxy instances. If that proxy is unreachable or refuses your server, enable **Fetch tabs directly from Ultimate Guitar** in the app's config panel (this may eventually get the server IP rate-limited by Ultimate Guitar).

The config panel also exposes the tab cache backend (memory/disk/off), its duration, and restarts the service on change.

Version upgrades must currently be done manually in the package: upstream publishes on PyPI but does not tag its Git repository, so the autoupdate bot cannot follow it.
