#!/bin/bash

target_file="$HOME/.config/bin/target"
ip_target=$(awk '{print $1}' "$target_file" 2>/dev/null)
name_target=$(awk '{$1=""; print $0}' "$target_file" 2>/dev/null | xargs)

if [[ -n "$ip_target" && -n "$name_target" ]]; then
    echo "%{F#d62828}什%{F#f2ecec} $ip_target - $name_target "
elif [[ -n "$ip_target" ]]; then
    echo "%{F#d62828}什%{F#f2ecec} $ip_target "
else
    echo "%{F#d62828}什%{u-}%{F#f2ecec} No target "
fi
