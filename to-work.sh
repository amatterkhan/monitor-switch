#!/bin/bash
set -eu
cd "$(dirname "$0")"
ddc=/opt/homebrew/bin/m1ddc
[[ $("$ddc" display list) == "$(cat display.local)" ]] || exit 1
[[ $("$ddc" get input) == 15 ]] || exit 1
[[ ${1:-} == check ]] || "$ddc" set input 17
