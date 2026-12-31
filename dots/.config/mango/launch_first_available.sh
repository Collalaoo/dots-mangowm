#!/usr/bin/env bash
# Launch the first available command from "$@" (each arg = a command name,
# optionally followed by literal args) No dynamic execution: args are split with
# read -a (word splitting only, no expansion) and exec'd as an argv array.
for cmd in "$@"; do
    [[ -z "$cmd" ]] && continue
    read -r -a argv <<< "$cmd"
    [[ ${#argv[@]} -eq 0 ]] && continue
    command -v "${argv[0]}" >/dev/null 2>&1 || continue
    "${argv[@]}" &
    exit
done
