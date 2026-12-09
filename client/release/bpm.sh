#!/bin/sh
printf '\033c\033]0;%s\a' bpm
base_path="$(dirname "$(realpath "$0")")"
"$base_path/bpm.x86_64" "$@"
