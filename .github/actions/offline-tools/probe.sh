#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
set -euo pipefail

# A service may put a legacy system Git ahead of a newer runner install.
# Keep the same absolute executable for tests that clear their child PATH.
git_bin=""
while IFS= read -r candidate; do
  [[ "$candidate" = /* ]] || continue
  if "$candidate" --list-cmds=builtins 2>/dev/null | grep -Fx diff-pairs >/dev/null; then
    git_bin="$candidate"
    break
  fi
done < <(type -aP git || true)
if [[ -z "$git_bin" ]]; then
  echo "::error::Offline parity tests require Git with built-in diff-pairs on PATH." >&2
  exit 1
fi
echo "LIBRA_TEST_GIT_BIN=$git_bin" >> "$GITHUB_ENV"
dirname "$git_bin" >> "$GITHUB_PATH"

# Prefer an existing runtime so warm runners can work without a download.
if node -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 22 ? 0 : 1)' 2>/dev/null; then
  echo "install_node=false" >> "$GITHUB_OUTPUT"
else
  echo "install_node=true" >> "$GITHUB_OUTPUT"
fi
