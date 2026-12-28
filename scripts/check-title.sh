#!/bin/sh
# Checks a commit or pull request title: GH-<issue number>: <short summary>

if ! printf '%s\n' "$1" | grep -qE '^GH-[1-9][0-9]*: [^ ]'; then
    echo "Wrong title: $1" >&2
    echo "Expected:    GH-<issue number>: <short summary>, e.g. GH-42: fix the date filter" >&2
    exit 1
fi
