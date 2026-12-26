#!/usr/bin/env bash
# Installs the committed formula with Homebrew, the way a user would, and runs its test.
set -euo pipefail

brew=brew
command -v brew >/dev/null 2>&1 || brew=/home/linuxbrew/.linuxbrew/bin/brew
version="$(sed -n 's/^  version "\(.*\)"$/\1/p' Formula/shipwright.rb)"

"$brew" tap sethdford/shipwright "$PWD"
"$brew" install sethdford/shipwright/shipwright
"$brew" test sethdford/shipwright/shipwright

prefix="$("$brew" --prefix)"
installed="$(PATH="$prefix/bin:$PATH" "$prefix/bin/shipwright" version)"
if [[ "$installed" != *"v${version} "* ]]; then
  echo "The formula says ${version}, but the installed command says: ${installed}" >&2
  exit 1
fi
echo "Homebrew installs Shipwright ${version}"
