#!/usr/bin/env bash
# Clean-install check: takes the latest published release of claude-mods as a stranger would (fresh HOME,
# empty folder, bare PATH, nothing from this checkout) and proves the marketplace in it is installable:
# every plugin the catalog lists exists in the archive with a manifest that agrees with the catalog, and
# every install command in the README names a plugin in the catalog. When the claude CLI is on the PATH it
# also runs `claude plugin validate` on the catalog. A missing release is a failure, never a skip.
# Optional: GH_TOKEN lifts the GitHub API rate limit.
set -euo pipefail

repo=Egoushka/claude-mods
name=claude-mods

if [[ -z "${OUTSIDER_CLEAN:-}" ]]; then
  self="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
  work=$(mktemp -d)
  mkdir -p "$work/home" "$work/cwd" "$work/tmp"
  cd "$work/cwd"
  exec env -i HOME="$work/home" TMPDIR="$work/tmp" PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin \
    OUTSIDER_CLEAN=1 OUTSIDER_WORK="$work" ${GH_TOKEN:+GH_TOKEN="$GH_TOKEN"} bash "$self"
fi
trap 'rm -rf "$OUTSIDER_WORK"' EXIT

step() { printf '\n== %s\n' "$*"; }
die() { printf 'OUTSIDER-FAIL: %s\n' "$*" >&2; exit 1; }
command -v curl >/dev/null || die "curl is not on the bare PATH"
command -v tar >/dev/null || die "tar is not on the bare PATH"

step "latest release of $repo"
auth=(); [[ -n "${GH_TOKEN:-}" ]] && auth=(-H "Authorization: Bearer $GH_TOKEN")
api=$(curl -sS ${auth[@]+"${auth[@]}"} -w '\n%{http_code}' "https://api.github.com/repos/$repo/releases/latest") || die "cannot reach api.github.com"
code=${api##*$'\n'}; body=${api%$'\n'*}
case "$code" in
  200) ;;
  404) die "$repo has no published release yet: nothing a stranger could install" ;;
  403|429) die "GitHub API rate limit (HTTP $code); set GH_TOKEN and run again" ;;
  *) die "release lookup answered HTTP $code" ;;
esac
tag=$(sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' <<<"$body" | head -n 1)
[[ -n "$tag" ]] || die "the release answer has no tag_name"
echo "latest: $tag"

step "download the release archive"
mkdir -p "$HOME/src"
curl -fsSL "https://github.com/$repo/archive/refs/tags/$tag.tar.gz" -o "$HOME/archive.tar.gz" || die "cannot download the archive of $tag"
tar -xzf "$HOME/archive.tar.gz" -C "$HOME/src" --strip-components=1
cd "$HOME/src"

# First top-level "key": "value" line of a manifest (the pretty-printed layout the catalog and plugin.json use).
top() { sed -n "s/^  \"$1\": *\"\\(.*\\)\",\{0,1\}\$/\\1/p" "$2" | head -n 1; }

step "the catalog lists installable plugins"
catalog=.claude-plugin/marketplace.json
[[ -f "$catalog" ]] || die "the archive has no $catalog, so 'claude plugin install --marketplace $repo' finds nothing"
[[ -n "$(top name "$catalog")" ]] || die "$catalog has no marketplace name"
names=$(sed -n 's/^      "name": *"\([^"]*\)".*/\1/p' "$catalog")
[[ -n "$names" ]] || die "$catalog lists no plugin"
count=0
for plugin in $names; do
  entry=$(awk -v n="$plugin" '$0 ~ "^      \"name\": \""n"\"" {f=1} f&&/^    }/ {exit} f' "$catalog")
  source=$(sed -n 's/^      "source": *"\([^"]*\)".*/\1/p' <<<"$entry")
  cat_version=$(sed -n 's/^      "version": *"\([^"]*\)".*/\1/p' <<<"$entry")
  dir=${source#./}
  [[ -d "$dir" ]] || die "$plugin: source $source is not in the archive"
  manifest="$dir/.claude-plugin/plugin.json"
  [[ -f "$manifest" ]] || die "$plugin: no $manifest"
  [[ "$(top name "$manifest")" == "$plugin" ]] || die "$plugin: plugin.json names '$(top name "$manifest")'"
  [[ -n "$(top description "$manifest")" ]] || die "$plugin: plugin.json has no description"
  [[ "$(top version "$manifest")" == "$cat_version" ]] || die "$plugin: catalog says $cat_version, plugin.json says $(top version "$manifest")"
  [[ -f "$dir/hooks/hooks.json" ]] || die "$plugin: no hooks/hooks.json"
  [[ -f "$dir/README.md" ]] || die "$plugin: no README.md"
  grep -q "plugin install $plugin --marketplace $repo\$" "$dir/README.md" || die "$plugin: its README has no 'plugin install $plugin --marketplace $repo' line"
  echo "ok   $plugin $cat_version"
  count=$((count + 1))
done
echo "$count plugins"

step "README install commands name plugins in the catalog"
installs=$(sed -n 's/.*plugin install \([A-Za-z0-9._-]*\) .*--marketplace \([A-Za-z0-9._/-]*\).*/\1 \2/p' README.md)
[[ -n "$installs" ]] || die "README has no 'plugin install <name> --marketplace <repo>' command"
while read -r plugin source; do
  [[ "$source" == "$repo" ]] || die "README installs from '$source', not $repo"
  grep -qx "$plugin" <<<"$names" || die "README installs '$plugin', which the catalog does not list"
  echo "ok   $plugin"
done <<<"$installs"

step "README links to a mod folder resolve"
links=$(grep -o '(mods/[A-Za-z0-9._-]*)' README.md | tr -d '()' | sort -u)
for link in $links; do [[ -d "$link" ]] || die "README links $link, which is not in the archive"; done
echo "$(wc -w <<<"$links" | tr -d ' ') links"

if command -v claude >/dev/null; then
  step "claude plugin validate"
  out=$(claude plugin validate "$HOME/src" 2>&1) || { echo "$out"; die "claude plugin validate rejected the catalog"; }
  tail -n 1 <<<"$out"
fi

echo
echo "OUTSIDER-OK: $name $tag: $count plugins installable from the published release"
