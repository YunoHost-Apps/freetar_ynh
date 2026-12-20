#!/bin/bash

#=================================================
# COMMON VARIABLES AND CUSTOM HELPERS
#=================================================

python_app_install() {
	python3 -m venv "$install_dir/venv"
	chown -R "$app:$app" "$install_dir/venv"
	# shortcut: legacy sdists (jsmin, htmlminf) have no wheels and need build isolation off; upgrade to plain `uv pip install` if upstream ever drops them
	TMPDIR=/var/tmp ynh_exec_as_app "$install_dir/venv/bin/pip" install -q --upgrade pip setuptools wheel poetry-core
	TMPDIR=/var/tmp ynh_exec_as_app "$install_dir/venv/bin/pip" install -q --no-build-isolation "$install_dir/src"
}
