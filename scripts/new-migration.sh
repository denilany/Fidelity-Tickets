#!/usr/bin/env bash

set -euo pipefail

if [[ $# -ne 1 ]]; then
  printf 'Usage: %s <migration_description>\n' "$0" >&2
  exit 2
fi

description="$1"
if [[ ! "$description" =~ ^[a-z][a-z0-9_]*$ ]]; then
  printf 'Migration description must start with a lowercase letter and contain only lowercase letters, numbers, and underscores.\n' >&2
  exit 2
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd -- "$script_dir/.." && pwd)"
migrations_dir="$project_dir/db/migrations"
mkdir -p "$migrations_dir"

last_version=0
shopt -s nullglob
for migration_file in "$migrations_dir"/[0-9][0-9][0-9][0-9][0-9][0-9]_*.up.sql; do
  filename="$(basename -- "$migration_file")"
  version="${filename%%_*}"
  if (( 10#$version > last_version )); then
    last_version=$((10#$version))
  fi
done

next_version=$((last_version + 1))
if (( next_version > 999999 )); then
  printf 'Migration sequence is exhausted.\n' >&2
  exit 1
fi

version="$(printf '%06d' "$next_version")"
up_file="$migrations_dir/${version}_${description}.up.sql"
down_file="$migrations_dir/${version}_${description}.down.sql"

if [[ -e "$up_file" || -e "$down_file" ]]; then
  printf 'Migration pair already exists for version %s and description %s.\n' "$version" "$description" >&2
  exit 1
fi

tmp_up="$(mktemp "$migrations_dir/.${version}_${description}.up.XXXXXX")"
tmp_down="$(mktemp "$migrations_dir/.${version}_${description}.down.XXXXXX")"
trap 'rm -f -- "$tmp_up" "$tmp_down"' EXIT

cat > "$tmp_up" <<'SQL'
-- Apply this migration.
SQL

cat > "$tmp_down" <<'SQL'
-- Reverse this migration.
SQL

mv -- "$tmp_up" "$up_file"
mv -- "$tmp_down" "$down_file"
trap - EXIT

printf 'Created migration pair:\n%s\n%s\n' "$up_file" "$down_file"
