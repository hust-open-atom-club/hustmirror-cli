#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."
. ./src/core.sh
. ./src/cli.sh
. ./output/mirrors/radxa-deb.sh
. ./output/mirrors/linux-next.git.sh

has_command() { command -v "$1" >/dev/null 2>&1; }
print_status() { :; }
print_success() { :; }
print_error() { printf '%s\n' "$*" >&2; }
print_question() { printf '%s\n' "$*"; }
print_warning() { printf '%s\n' "$*"; }
print_info() { printf '%s\n' "$*"; }
confirm() { echo "Unexpected interactive prompt" >&2; exit 1; }

rsetup() { :; }
_radxa_deb_can_recover() { return 0; }
# Exercise the generated function names without changing system configuration.
_radxa_deb_install() { echo "deploy radxa-deb"; }
_radxa_deb_uninstall() { echo "recover radxa-deb"; }
_linux_next_git_install() { echo "deploy linux-next.git"; }
_linux_next_git_uninstall() { echo "recover linux-next.git"; }

supported_softwares='radxa-deb linux-next.git'
set_mirror_list no
[ "$ready_to_install" = ' radxa-deb' ]
[ "$unsure_to_install" = ' linux-next.git' ]
set_mirror_recover_list no
[ "$ready_to_uninstall" = ' radxa-deb' ]
[ "$(cli_main deploy radxa-deb linux-next.git)" = 'deploy radxa-deb
deploy linux-next.git' ]
[ "$(cli_main recover radxa-deb linux-next.git)" = 'recover radxa-deb
recover linux-next.git' ]
[ "$(cli_main autorecover)" = 'recover radxa-deb' ]

echo "Mirror dispatch tests passed."
