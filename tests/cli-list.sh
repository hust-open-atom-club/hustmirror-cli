#!/usr/bin/env sh
set -e

cd "$(dirname "$0")/.."
. ./src/core.sh
. ./src/cli.sh

print_status() { :; }
print_info() { printf '%s\n' "$*"; }
print_warning() { printf '%s\n' "$*"; }
print_supported() { printf '%s\n' "$supported_softwares"; }
has_command() { command -v "$1" >/dev/null 2>&1; }
confirm() {
	printf '%s\n' 'Unexpected interactive prompt' >&2
	exit 99
}
_ready_check() { return 0; }
_unavailable_check() { return 1; }
_installed_check() { return 0; }
_installed_is_deployed() { return 0; }

supported_softwares='ready unsure unavailable installed'
for alias in list l; do
	output=$(cli_main "$alias")
	printf '%s\n' "$output" | grep -q '^[[:blank:]]\+ready$'
	printf '%s\n' "$output" | grep -q '^[[:blank:]]\+unsure$'
done

supported_softwares='unavailable installed'
output=$(cli_main list)
printf '%s\n' "$output" | grep -q '^No software is ready to install[.]$'

supported_softwares='ready'
set_mirror_list no
set_mirror_list no
[ "$ready_to_install" = ' ready' ]
