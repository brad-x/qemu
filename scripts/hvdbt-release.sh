#!/bin/bash
# Tags a release of our QEMU and makes its patch file: see HVDBT.md
#   scripts/hvdbt-release.sh v11.2.0-hvdbt.1 [folder for the file]
set -euo pipefail
tag=${1:?which tag, such as v11.2.0-hvdbt.1?}
folder=$(cd "${2:-.}" && pwd)
cd "$(dirname "$0")/.."
upstream=${tag%-hvdbt.*}
file=$folder/qemu-${tag#v}.patch

[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo "commit your changes first" >&2; exit 1; }
git merge-base --is-ancestor "$upstream" HEAD || { echo "this branch isn't on $upstream" >&2; exit 1; }
{ echo "QEMU ${upstream#v} with the changes of $tag, https://git.brad-x.com/brad/qemu"; echo
  git log --reverse --format='  %s' "$upstream..HEAD" -- . ':!HVDBT.md' ':!scripts/hvdbt-release.sh'; echo
  git -c core.abbrev=10 diff --no-ext-diff --no-renames "$upstream" HEAD -- . ':!HVDBT.md' ':!scripts/hvdbt-release.sh'; } > "$file"

# As the packages apply it: with patch, on QEMU's own archive
work=$(mktemp -d "${TMPDIR:-/tmp}/hvdbt-release.XXXXXX")
archive=${QEMU_ARCHIVE:-$work/qemu.tar.xz}
[ -f "$archive" ] || curl -fL -o "$archive" "https://download.qemu.org/qemu-${upstream#v}.tar.xz"
mkdir "$work/qemu"
tar -xf "$archive" -C "$work/qemu" --strip-components 1
patch -d "$work/qemu" -p1 -s < "$file"
git diff --name-only --no-renames --diff-filter=d "$upstream" HEAD -- . ':!HVDBT.md' ':!scripts/hvdbt-release.sh' | while read -r name; do
    git show "HEAD:$name" | cmp - "$work/qemu/$name"
done
rm -rf "$work"

git tag -a "$tag" -m "QEMU ${upstream#v} with our changes, release ${tag##*.}"
shasum -a 256 "$file"
