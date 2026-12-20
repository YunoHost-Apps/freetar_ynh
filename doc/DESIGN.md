# freetar_ynh — design notes

## App shape

Flask/waitress WSGI app published on PyPI as an sdist (`freetar`), no database,
no login, favorites live in the browser's localStorage. One process, one HTTP
port, disk or RAM response caching (flask-caching) to spare upstream requests.

## Maintainer map

| Concern | Where |
|---|---|
| Source pin + integrity | `manifest.toml [resources.sources.main]` (PyPI sdist, sha256) |
| Python floor patch | `patches/main/relax-python-pin.patch` |
| venv build | `_common.sh python_app_install()` (install + upgrade) |
| Runtime knobs | settings `cache_mode`, `cache_timeout`, `fetch_mode` (+ derived `freetar_local`) → rendered into the unit by `conf/systemd.service` |
| Panel → unit coupling | `scripts/config` setters re-run `ynh_config_add_systemd` |

## Key decisions

- **Root-path-only.** Upstream templates hardcode absolute URLs (`/static/…`,
  `/search`), so any subfolder install renders a broken page. Path question
  defaults to `/`, install and change_url refuse anything else, and
  `tests.toml` excludes `install.subdir`/`change_url`.
- **`>=3.11.5` pin relaxed to `>=3.11`.** Bookworm ships 3.11.2. Verified on
  3.11.2: import, boot, search and tab pages all work; the pin is an upstream
  dev convenience, not a real dependency floor. Re-check on every bump.
- **PyPI sdist, not the GitHub tarball.** Upstream tags on GitHub stop at
  v0.1.18 while PyPI carries 0.23.0+, so the sdist is the only complete
  release channel. Consequence: `autoupdate.strategy` cannot exist
  (no tags to follow); bumps are manual — documented in ADMIN.
- **venv rebuilt wholesale on upgrade** (`--full_replace`, no `--keep`): the
  tree is small, a clean resolve beats drift between app and deps.
- **Legacy sdist deps (jsmin, htmlminf)** have no wheels, hence pip is run
  with `--no-build-isolation` after seeding `pip setuptools wheel poetry-core`.
  `TMPDIR=/var/tmp` because the unit-level PrivateTmp does not apply to
  scripts but CI sandboxes otherwise vary.
- **Banner-based readiness.** waitress logs `Running freetar <v> backend on …`
  at INFO to stderr; the unit appends both streams to
  `/var/log/$app/$app.log`, which is also what `wait_until` tails by default.
- **`fetch_mode` default = public proxy.** `FREETAR_LOCAL=1` hits
  ultimate-guitar.com directly and can get the server IP blocked; admins opt
  in via the panel (the boolean is normalized to `freetar_local` 0/1 at
  install, upgrade and panel-set time).
