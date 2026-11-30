#!/usr/bin/env bats

load helper

setup() {
	ts_setup
	mkdir -p "${DOTFILES_DIR}/.hooks/post-stow.d"
}
teardown() { ts_teardown; }

_hook() {
	cat >"${DOTFILES_DIR}/.hooks/post-stow.d/$1.sh" <<EOF
echo "\${DOT_LAYER}:\${DOT_ACTION}:\${DOT_DRY}" >>"${TEST_TMP}/log"
$2
EOF
}

@test "flavour_run_hooks runs the hook of each given layer with its env" {
	_hook common ""
	_hook work ""
	run flavour_run_hooks stow common work
	[ "$status" -eq 0 ]
	[ "$(cat "${TEST_TMP}/log")" = "$(printf 'common:stow:\nwork:stow:')" ]
}

@test "flavour_run_hooks skips layers without a hook and inactive layers" {
	_hook personal ""
	run flavour_run_hooks stow common work
	[ "$status" -eq 0 ]
	[ ! -e "${TEST_TMP}/log" ]
}

@test "flavour_run_hooks passes unstow and dry run through" {
	_hook work ""
	DOT_DRY=1 run flavour_run_hooks unstow work
	[ "$status" -eq 0 ]
	[ "$(cat "${TEST_TMP}/log")" = "work:unstow:1" ]
}

@test "a failing hook only warns and does not stop later hooks" {
	_hook common "exit 3"
	_hook work ""
	run flavour_run_hooks stow common work
	[ "$status" -eq 0 ]
	grep -q "^work:stow:" "${TEST_TMP}/log"
}

@test "work hook materializes fiege-claude symlinks as real files" {
	mkdir -p "${TEST_TMP}/src" "${HOME}/.config/fiege-claude"
	echo '{}' >"${TEST_TMP}/src/settings.json"
	echo 'alias x=y' >"${TEST_TMP}/src/dot-bashrc"
	ln -s "${TEST_TMP}/src/settings.json" "${HOME}/.config/fiege-claude/settings.json"
	ln -s "${TEST_TMP}/src/dot-bashrc" "${HOME}/.config/fiege-claude/.bashrc"

	run env DOT_ACTION=stow bash "${REPO_ROOT}/.hooks/post-stow.d/work.sh"
	[ "$status" -eq 0 ]
	dst="${HOME}/.local/state/fiege-claude-rc"
	[ -f "${dst}/settings.json" ] && [ ! -L "${dst}/settings.json" ]
	[ -f "${dst}/bashrc" ] && [ ! -L "${dst}/bashrc" ]
	[ ! -e "${dst}/.bashrc" ]
	[ "$(cat "${dst}/bashrc")" = "alias x=y" ]

	run env DOT_ACTION=unstow DOT_DRY=1 bash "${REPO_ROOT}/.hooks/post-stow.d/work.sh"
	[ "$status" -eq 0 ]
	[ -f "${dst}/settings.json" ]

	run env DOT_ACTION=unstow bash "${REPO_ROOT}/.hooks/post-stow.d/work.sh"
	[ "$status" -eq 0 ]
	[ ! -e "${dst}" ]
}

@test "work hook dry run creates nothing" {
	mkdir -p "${HOME}/.config/fiege-claude"
	echo '{}' >"${HOME}/.config/fiege-claude/settings.json"
	run env DOT_ACTION=stow DOT_DRY=1 bash "${REPO_ROOT}/.hooks/post-stow.d/work.sh"
	[ "$status" -eq 0 ]
	[ ! -e "${HOME}/.local/state/fiege-claude-rc" ]
}
