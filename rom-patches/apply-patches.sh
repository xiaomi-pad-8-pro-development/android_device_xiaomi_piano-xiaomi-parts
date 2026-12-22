#!/bin/bash
# Apply this add-on's changes to ROM source projects.
# Usage, from the top of the ROM tree: apply-patches.sh <name> <patch-dir>
#
# <patch-dir>/<project>/*.patch, with the project path's "/" written as "_".
# Several add-ons may patch the same project: each keeps a copy of the series
# it applied in that project's .git/<name>-patches and, when its series
# changes, reverts only its own old patches before applying the new ones.
# The projects it patched are listed in .repo/<name>-projects, so a project
# that drops out of the series gets its old patches reverted too.
set -e
if [[ $# != 2 || ! $1 =~ ^[A-Za-z0-9._-]+$ || ! -d .repo ]]; then
  echo "Run from the ROM root with an add-on name and patch directory" >&2
  exit 1
fi
NAME=$1
DIR=$(cd "$2" && pwd)
TOP=$(pwd)
STATE="$TOP/.repo/$NAME-projects"

# Plan each project in a private index. A later patch can rewrite earlier
# hunks, so recognize a prefix by reversing it in descending order.
update_series() (
  set -e
  local project=$1 applied=$2 dir=$3 tmp before base i n p file
  local -a old=() new=() files=()
  cd "$TOP/$project"
  if [ "$(git rev-parse --show-prefix)" != "" ]; then
    echo "$NAME: $project must be a separate Git checkout" >&2
    exit 1
  fi
  shopt -s nullglob
  if [ -d "$applied" ]; then old=("$applied"/*.patch); fi
  if [ -n "$dir" ]; then
    new=("$dir"/*.patch)
    if [ ${#new[@]} -eq 0 ]; then
      echo "$NAME: no patches in $dir" >&2
      exit 1
    fi
  fi
  [ -n "$dir" ] || [ ${#old[@]} -gt 0 ] || exit 0
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  export GIT_INDEX_FILE="$tmp/index"
  # Do not stage or hash unrelated ROM changes, untracked files or secrets.
  for p in "${old[@]}" "${new[@]}"; do
    git apply --numstat -z "$p" >> "$tmp/stats"
  done
  while IFS= read -r -d '' file; do
    file=${file#*$'\t'}
    file=${file#*$'\t'}
    if [ -z "$file" ]; then echo "$NAME: unsupported rename in $project" >&2; exit 1; fi
    if [ -e "$file" ] || [ -L "$file" ]; then files+=("$file"); fi
  done < "$tmp/stats"
  git read-tree --empty
  if [ ${#files[@]} -gt 0 ]; then git --literal-pathspecs add -f -- "${files[@]}"; fi
  before=$(git write-tree)
  base=$before

  reverse_prefix() {
    local count=$1 j
    shift
    for ((j=count; j>0; j--)); do
      git apply --cached -R "${!j}" 2>"$tmp/reverse" || return 1
    done
  }

  # A changed series may replace a previously applied version. If the
  # project was reset, retry directly against the actual working files.
  if [ ${#old[@]} -gt 0 ] && { [ -z "$dir" ] || ! diff -rq "$applied" "$dir" >/dev/null; }; then
    if reverse_prefix "${#old[@]}" "${old[@]}"; then
      base=$(git write-tree)
    elif [ -z "$dir" ]; then
      cat "$tmp/reverse" >&2
      exit 1
    fi
  fi
  for ((n=${#new[@]}; n>=0; n--)); do
    git read-tree "$base"
    reverse_prefix "$n" "${new[@]}" || continue
    git read-tree "$base"
    for ((i=n; i<${#new[@]}; i++)); do
      git apply --cached "${new[i]}" 2>"$tmp/error" || break
    done
    if [ "$i" -eq "${#new[@]}" ]; then break; fi
  done
  if [ "$n" -lt 0 ]; then
    echo "$NAME: conflicting series in $project, files and patch state unchanged" >&2
    cat "$tmp/error" >&2
    exit 1
  fi
  git diff --cached --binary --src-prefix=a/ --dst-prefix=b/ --no-renames --no-ext-diff "$before" > "$tmp/change"
  unset GIT_INDEX_FILE
  if [ -s "$tmp/change" ]; then
    git apply "$tmp/change"
    echo "$NAME: updated $project ($n patches already present)"
  else
    echo "$NAME: already applied: $project"
  fi
  if [ -n "$dir" ]; then
    mkdir -p "$tmp/record"
    cp "${new[@]}" "$tmp/record/"
    if [ -d "$applied" ] && diff -rq "$applied" "$tmp/record" >/dev/null; then exit 0; fi
    rm -rf "$applied"
    mv "$tmp/record" "$applied"
  else
    rm -rf "$applied"
  fi
)

# The Global audio HAL imports Xiaomi extensions from this project.
# Check it before changing any of the other framework repositories.
pal=hardware/qcom-caf/sm8750/audio/pal
if [ -d "$DIR/${pal//\//_}" ]; then
  if ! prefix=$(git -C "$TOP/$pal" rev-parse --show-prefix 2>/dev/null) || [ -n "$prefix" ]; then
    echo "$NAME: missing PAL checkout at $pal. Sync the audio sources first." >&2
    exit 1
  fi
fi

projects=()
for d in "$DIR"/*/; do
  [ -d "$d" ] || continue
  project=$(basename "$d" | tr _ /)
  git -C "$TOP/$project" rev-parse --git-dir >/dev/null 2>&1 || {
    echo "$NAME: skipping $project, not in this tree"; continue; }
  projects+=("$project")
  applied="$(git -C "$TOP/$project" rev-parse --absolute-git-dir)/$NAME-patches"
  update_series "$project" "$applied" "$d"
done

# Revert the projects this add-on no longer patches.
if [ -f "$STATE" ]; then
  while read -r project; do
    [ -n "$project" ] || continue
    [[ " ${projects[*]} " == *" $project "* ]] && continue
    git -C "$TOP/$project" rev-parse --git-dir >/dev/null 2>&1 || continue
    applied="$(git -C "$TOP/$project" rev-parse --absolute-git-dir)/$NAME-patches"
    [ -d "$applied" ] || continue
    update_series "$project" "$applied" ""
    echo "$NAME: reverted: $project"
  done < "$STATE"
fi
if [ ${#projects[@]} -gt 0 ]; then
  printf '%s\n' "${projects[@]}" > "$STATE"
else
  : > "$STATE"
fi
