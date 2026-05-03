#!/usr/bin/env bash

set -euo pipefail

normalize_packages() {
  local raw="$1"
  raw="${raw//,/ }"
  raw="${raw//$'\n'/ }"
  raw="${raw//$'\r'/ }"
  printf '%s' "$raw"
}

build_targets() {
  local raw_packages="$1"
  local resolved_packages

  resolved_packages="$(normalize_packages "$raw_packages")"

  if [[ -z "${resolved_packages// }" ]]; then
    echo "No packages specified; building default flake package (#)."
    nix build .#
    return
  fi

  for package in $resolved_packages; do
    local target

    if [[ "$package" == \#* || "$package" == .* ]]; then
      target="$package"
    else
      target=".#$package"
    fi

    echo "Building $target"
    nix build "$target"
  done
}

commit_and_push_flake_lock() {
  local commit_message="$1"
  local git_user_name="$2"
  local git_user_email="$3"
  local ref_name="$4"

  if [[ ! -f "flake.lock" ]]; then
    echo "flake.lock not found; nothing to commit"
    return
  fi

  if git diff --quiet -- flake.lock; then
    echo "flake.lock unchanged; nothing to commit"
    return
  fi

  git config user.name "$git_user_name"
  git config user.email "$git_user_email"
  git add flake.lock
  git commit -m "$commit_message"

  if [[ -z "${ref_name:-}" ]]; then
    echo "GITHUB_REF_NAME is not set; skipping push"
    return
  fi

  git push origin "HEAD:${ref_name}"
}

main() {
  local packages="${INPUT_PACKAGES:-}"
  local commit_message="${INPUT_COMMIT_MESSAGE:-chore(nix): update flake.lock}"
  local git_user_name="${INPUT_GIT_USER_NAME:-github-actions[bot]}"
  local git_user_email="${INPUT_GIT_USER_EMAIL:-41898282+github-actions[bot]@users.noreply.github.com}"
  local ref_name="${GITHUB_REF_NAME:-}"

  if ! command -v nix >/dev/null 2>&1; then
    echo "nix command not found. Install Nix in the workflow before this action."
    exit 1
  fi

  nix flake update
  build_targets "$packages"
  commit_and_push_flake_lock "$commit_message" "$git_user_name" "$git_user_email" "$ref_name"
}

main "$@"
