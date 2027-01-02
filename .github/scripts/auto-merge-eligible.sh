#!/usr/bin/env bash
# ADV-1796: decide whether an open PR may be auto-merged.
#   usage: auto-merge-eligible.sh <pr-number>      (needs GH_TOKEN and REPO=<owner>/<repo>)
#   exit 0 = eligible, 1 = not eligible (reason on stdout), 2 = could not decide
# Eligible only if ALL hold:
#   - the PR author is in AUTO_MERGE_AUTHORS (space-separated logins)
#   - the head branch lives in this repository (no forks)
#   - every changed file is added or modified (no removed/renamed/copied) and is advisories/<year>/<name>.json
#   - the file list is complete (the files API returns at most 3000 files)
set -uo pipefail

N="${1:?usage: $0 <pr-number>}"
: "${REPO:?REPO is required}"
AUTHORS="${AUTO_MERGE_AUTHORS:-siddharth-kundu-cs cleanstart-community-admin}"

pr=$(gh api "repos/$REPO/pulls/$N") || { echo "could not read PR #$N"; exit 2; }
author=$(jq -r '.user.login' <<<"$pr")
head_repo=$(jq -r '.head.repo.full_name // ""' <<<"$pr")
changed=$(jq -r '.changed_files' <<<"$pr")

case " $AUTHORS " in
  *" $author "*) ;;
  *) echo "author '$author' is not an auto-merge author"; exit 1 ;;
esac
[ "$head_repo" = "$REPO" ] || { echo "head branch is in '$head_repo', not $REPO"; exit 1; }

files=$(gh api --paginate "repos/$REPO/pulls/$N/files?per_page=100" --jq '.[] | [.status, .filename] | @tsv') \
  || { echo "could not list files of PR #$N"; exit 2; }
listed=$(grep -c . <<<"$files" || true)
[ "$listed" = "$changed" ] || { echo "file list incomplete ($listed of $changed listed)"; exit 1; }

bad=$(awk -F'\t' '!($1=="added" || $1=="modified") || $2 !~ /^advisories\/[0-9][0-9][0-9][0-9]\/[^\/]+\.json$/' <<<"$files")
[ -z "$bad" ] || { echo "not allowed: $(head -3 <<<"$bad" | tr '\t\n' ' ')"; exit 1; }

echo "eligible: $author, same repository, $changed added/modified advisories/*.json file(s)"
exit 0
