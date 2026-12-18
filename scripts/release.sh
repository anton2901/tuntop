#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail

die() { printf 'release: %s\n' "$*" >&2; exit 1; }
cd "$(dirname "$0")/.."
mode=${1:-}
tag=${2:-}
[[ $# == 2 && ( $mode == --dry-run || $mode == --push ) ]] ||
    die "usage: $0 --dry-run|--push vX.Y.Z[-rc.N]"

number='(0|[1-9][0-9]*)'
pattern="^v$number[.]$number[.]$number(-rc[.]$number)?$"
[[ $tag =~ $pattern ]] || die "expected TAG=vX.Y.Z or TAG=vX.Y.Z-rc.N"
sha=$(git rev-parse --verify HEAD)
status=$(git status --porcelain --untracked-files=normal)
[[ -z $status ]] || die "working tree is dirty (including untracked files)"
ref="refs/tags/$tag"
if git show-ref --verify --quiet "$ref"; then
    die "$tag already exists locally"
fi

# Match the release workflow's changelog sections and RC fallback.
has_notes() {
    awk -v v="$1" '
        index($0, "## [" v "]") == 1 { section = 1; next }
        /^## \[/ { section = 0 }
        /^\[[^]]+\]: / { next }
        section && /[^[:space:]]/ { found = 1 }
        END { exit !found }
    ' CHANGELOG.md
}
if ! has_notes "${tag#v}"; then
    [[ $tag == *-rc.* ]] && has_notes Unreleased ||
        die "missing release notes for $tag in CHANGELOG.md"
fi

refs=$(git ls-remote --refs origin refs/heads/main "$ref")
main=$(awk '$2 == "refs/heads/main" {print $1}' <<<"$refs")
[[ $sha == "$main" ]] || die "HEAD must match main on origin"
if awk -v ref="$ref" '$2 == ref {found = 1} END {exit !found}' <<<"$refs"; then
    die "$tag already exists on origin"
fi

printf 'Release %s at %s on origin\n' "$tag" "$sha"
if [[ $mode == --dry-run ]]; then
    echo "Dry run complete. No tag created or pushed."
    exit 0
fi
# Pin the checked commit even if HEAD moves. Never force or push other tags.
git push --no-follow-tags origin "$sha:$ref"
