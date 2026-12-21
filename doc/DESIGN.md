# freetar_ynh — packaging design

Flask/waitress search-and-proxy frontend for Ultimate Guitar tabs. The property
that shapes everything: upstream templates hardcode absolute URLs, so the app only
works at the root of a domain.

Anything not mentioned below is standard YunoHost boilerplate identical in most packages.

## Lifecycle
- **Install:** domain+path questions → root-path guard → PyPI sdist extracted and
  `patches/main/` auto-applied by `ynh_setup_source` → tree moved into `$install_dir/src`
  → venv built → settings defaults + unit/nginx/logrotate render → start gated on the
  backend banner.
- **Upgrade:** stop → source `--full_replace` → venv rebuilt clean → configs re-rendered
  → banner-gated start. Settings survive untouched; legacy `fetch_mode` values migrated.
- **Backup/restore:** install dir, data dir, nginx/systemd/logrotate files archived
  ([backup L17-L33](../scripts/backup#L17-L33)); restore re-adds the service entry
  ([restore L39](../scripts/restore#L39)); cache dir is archived but disposable.

## Decisions
- **Source:** PyPI sdist, sha256-pinned ([manifest L45-L48](../manifest.toml#L45-L48)).
  GitHub tags stop at v0.1.18 while PyPI carries 0.23.0+, so no `autoupdate` strategy is
  possible — bumps are manual (documented in ADMIN). Source tree relocated to
  `$install_dir/src` ([install L32-L33](../scripts/install#L32-L33)).
- **Runtime:** system `python3` + venv, no python resource pin. `relax-python-pin.patch`
  lowers `requires-python` to `>=3.11` for bookworm's 3.11.2
  ([patch L7-L8](../patches/main/relax-python-pin.patch#L7-L8)). Legacy sdist deps
  (jsmin, htmlminf) have no wheels → seeded pip/setuptools/wheel/poetry-core then
  `--no-build-isolation` ([_common.sh L10-L12](../scripts/_common.sh#L10-L12)).
- **Services:** single unit, no sidecars. Readiness = waitress banner
  `Running freetar .* backend on` on stderr, so the unit must append stderr to
  `/var/log/$app/$app.log` which `wait_until` tails
  ([install L61](../scripts/install#L61), [unit L1-L17](../conf/systemd.service#L1-L17)).
- **Storage:** no database, no server-side user state (favorites live in browser
  localStorage). flask-caching disk cache under `$data_dir/cache`
  ([manifest L54-L55](../manifest.toml#L54-L55)).
- **Auth:** no SSO, no LDAP — upstream has no login; single `visitors` permission
  ([manifest L40-L42](../manifest.toml#L40-L42)).
- **Email:** none.
- **Path:** root-only, enforced at install and change_url
  ([install L10-L12](../scripts/install#L10-L12),
  [change_url L14-L16](../scripts/change_url#L14-L16)); CI keeps it honest by forcing
  `args.path = "/"` and excluding `install.subdir`/`change_url`
  ([tests.toml L8-L10](../tests.toml#L8-L10)).
- **Ports/firewall:** loopback-only port from `[resources.ports]`
  ([manifest L61](../manifest.toml#L61)); nothing exposed.
- **Scheduler:** standard.
- **Migration:** upgrade maps legacy `local`/`proxy` fetch_mode strings to the boolean
  the panel validates ([upgrade L24](../scripts/upgrade#L24)).
- **Sandboxing:** unit default hardening, no exceptions.
- **Backup:** everything is static or regenerable; nothing excluded.
- **Admin-surface:** panel fields `cache_mode`, `cache_timeout`, `fetch_mode` render
  straight into unit env vars; the `fetch_mode` setter derives the `freetar_local`
  setting and re-renders the unit ([config L16-L19](../scripts/config#L16-L19)).

## Don't break
- The root-only trio must move together: `multi_instance = false`
  ([manifest L23](../manifest.toml#L23)), the two guards, the tests.toml exclusions.
  Dropping one makes CI or a live subfolder install render a broken UI.
- `requires-python` patch: re-check on every version bump — upstream may raise the real
  floor, and a stale no-op patch breaks the auto-apply with a patch-fail error.
- Never add `--keep` to the upgrade venv or drop the seeded `poetry-core` /
  `--no-build-isolation` pair — jsmin/htmlminf builds die otherwise
  ([_common.sh L10-L12](../scripts/_common.sh#L10-L12)).
- `fetch_mode` stays boolean `yes/no`: the config panel schema validates it; legacy
  string values only exist in pre-37ecade settings ([upgrade L24](../scripts/upgrade#L24)).
- Banner regex in `wait_until` couples to waitress log wording — if upstream rewords the
  startup banner, installs time out at the health gate ([install L61](../scripts/install#L61)).
