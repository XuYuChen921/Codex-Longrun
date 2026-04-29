#!/usr/bin/env bash
set -euo pipefail

project_path="."
task=""
force=0

usage() {
  cat <<'EOF'
Usage:
  init-longrun.sh [-p PROJECT_PATH] [-t TASK] [--force]

Options:
  -p, --project-path  Target project directory. Defaults to current directory.
  -t, --task          Initial task text written into OBJECTIVE.md.
  -f, --force         Overwrite existing longrun template files and managed AGENTS.md block.
  -h, --help          Show this help.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -p|--project-path)
      project_path="${2:-}"
      shift 2
      ;;
    -t|--task)
      task="${2:-}"
      shift 2
      ;;
    -f|--force)
      force=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$project_path" ]]; then
  echo "Project path cannot be empty." >&2
  exit 2
fi

root="$(cd "$project_path" && pwd)"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
skill_root="$(cd "$script_dir/.." && pwd)"
template_root="$skill_root/assets/project-template"

if [[ ! -d "$template_root" ]]; then
  echo "Template directory not found: $template_root" >&2
  exit 1
fi

created=()
updated=()
skipped=()

while IFS= read -r -d '' source_file; do
  base_name="$(basename "$source_file")"
  [[ "$base_name" == "AGENTS.longrun.md" ]] && continue

  relative="${source_file#"$template_root"/}"
  destination="$root/$relative"
  destination_dir="$(dirname "$destination")"
  mkdir -p "$destination_dir"

  if [[ -e "$destination" && "$force" -ne 1 ]]; then
    skipped+=("$relative")
    continue
  fi

  cp "$source_file" "$destination"
  if [[ "$force" -eq 1 && -e "$destination" ]]; then
    updated+=("$relative")
  else
    created+=("$relative")
  fi
done < <(find "$template_root" -type f -print0)

objective_path="$root/.codex/longrun/OBJECTIVE.md"
if [[ -n "${task//[[:space:]]/}" && -f "$objective_path" ]]; then
  normalized_task="$(printf '%s' "$task" | tr '\r\n' '  ')"
  if grep -Fq "[Describe the concrete delegated task here.]" "$objective_path"; then
    tmp_file="$(mktemp)"
    sed "s|\[Describe the concrete delegated task here.\]|$normalized_task|g" "$objective_path" > "$tmp_file"
    mv "$tmp_file" "$objective_path"
    updated+=(".codex/longrun/OBJECTIVE.md")
  fi
fi

snippet_path="$template_root/AGENTS.longrun.md"
agents_path="$root/AGENTS.md"
start_marker="<!-- codex-longrun:start -->"
end_marker="<!-- codex-longrun:end -->"
snippet="$(sed -e '${/^$/d;}' "$snippet_path")"

if [[ -f "$agents_path" ]]; then
  if grep -Fq "$start_marker" "$agents_path"; then
    if [[ "$force" -eq 1 ]]; then
      tmp_file="$(mktemp)"
      awk -v start="$start_marker" -v end="$end_marker" -v snippet="$snippet" '
        index($0, start) { print snippet; in_block=1; next }
        index($0, end) && in_block { in_block=0; next }
        !in_block { print }
      ' "$agents_path" > "$tmp_file"
      mv "$tmp_file" "$agents_path"
      updated+=("AGENTS.md")
    else
      skipped+=("AGENTS.md")
    fi
  else
    {
      printf '\n'
      printf '%s\n' "$snippet"
    } >> "$agents_path"
    updated+=("AGENTS.md")
  fi
else
  printf '%s\n' "$snippet" > "$agents_path"
  created+=("AGENTS.md")
fi

join_array_by_comma() {
  if [[ "$#" -eq 0 ]]; then
    return 0
  fi

  local first=1
  local item
  for item in "$@"; do
    if [[ "$first" -eq 1 ]]; then
      printf '%s' "$item"
      first=0
    else
      printf ', %s' "$item"
    fi
  done
}

echo "Project: $root"
echo "Created: $(join_array_by_comma "${created[@]+"${created[@]}"}")"
echo "Updated: $(join_array_by_comma "${updated[@]+"${updated[@]}"}")"
echo "Skipped: $(join_array_by_comma "${skipped[@]+"${skipped[@]}"}")"
echo
echo "Next prompt inside this project:"
echo 'Use $codex-longrun and execute the task in .codex/longrun/OBJECTIVE.md. Continue until done criteria pass or a stop rule triggers.'
