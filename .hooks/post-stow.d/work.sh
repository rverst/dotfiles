#!/usr/bin/env bash
# Materializes ~/.config/fiege-claude as real files for the fiege-claude
# container. Stow leaves relative symlinks into ~/.dotfiles there, which dangle
# once only that directory is mounted into the container. Point
# FIEGE_USER_RC_DIR (container/.env) at the target dir instead.

set -o errexit
set -o nounset
set -o pipefail

src="${HOME}/.config/fiege-claude"
dst="${HOME}/.local/state/fiege-claude-rc"

if [ "${DOT_ACTION}" = "unstow" ]; then
	if [ -n "${DOT_DRY:-}" ]; then
		echo "DRY RUN: would remove ${dst}"
	else
		rm -rf "${dst}"
	fi
	exit 0
fi

[ -d "${src}" ] || exit 0

if [ -n "${DOT_DRY:-}" ]; then
	echo "DRY RUN: would sync ${src} -> ${dst}"
	exit 0
fi

mkdir -p "${dst}"
rsync -aL --delete "${src}/" "${dst}/"
