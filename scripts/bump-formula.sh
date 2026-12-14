#!/usr/bin/env bash
# Rewrites Formula/bay.rb to the latest published Workbay release and opens a
# pull request with the change.
#
# Workbay publishes a separate archive for each platform, so the formula carries
# three url and sha256 pairs, two of them inside on_linux blocks. `brew bump`
# rewrites only the top-level pair and then reads the version back from the
# on_linux pair it left alone, so it refuses to run against this formula. Every
# pair is rewritten here instead, from the archives the release published.
#
# Set DRY_RUN=1 to rewrite the formula in the working tree without committing.
set -euo pipefail

repo="Errorific/Workbay"
formula="Formula/bay.rb"
targets=(aarch64-apple-darwin x86_64-unknown-linux-musl aarch64-unknown-linux-musl)

if command -v sha256sum >/dev/null 2>&1
then
  sha256=(sha256sum)
else
  sha256=(shasum -a 256)
fi

latest=$(curl --fail --silent --show-error --location --output /dev/null \
  --write-out '%{url_effective}' "https://github.com/${repo}/releases/latest")
tag=${latest##*/}
if [[ ${tag} != v* ]]
then
  printf 'could not read the latest release tag from %s\n' "${repo}" >&2
  exit 1
fi
version=${tag#v}

# The version is read from the first archive URL, which is the macOS one.
current=$(awk -F'/download/v' '/\/download\/v/ { split($2, parts, "/"); print parts[1]; exit }' "${formula}")
if [[ -z ${current} ]]
then
  printf 'no release URL found in %s\n' "${formula}" >&2
  exit 1
fi

newer=$(awk -v candidate="${version}" -v current="${current}" 'BEGIN {
  split(candidate, a, ".")
  split(current, b, ".")
  for (i = 1; i <= 3; i++) {
    if (a[i] + 0 > b[i] + 0) { print 1; exit }
    if (a[i] + 0 < b[i] + 0) { print 0; exit }
  }
  print 0
}')
if [[ ${newer} != 1 ]]
then
  printf '%s is at %s and the latest release is %s, so there is nothing to bump\n' \
    "${formula}" "${current}" "${version}"
  exit 0
fi

work=$(mktemp -d)
trap 'rm -rf "${work}"' EXIT

darwin=""
linux_intel=""
linux_arm=""
for target in "${targets[@]}"
do
  archive="bay-${version}-${target}.tar.gz"
  curl --fail --silent --show-error --location --output "${work}/${archive}" \
    "https://github.com/${repo}/releases/download/${tag}/${archive}"
  digest=$("${sha256[@]}" "${work}/${archive}")
  digest=${digest%% *}
  case ${target} in
    aarch64-apple-darwin) darwin=${digest} ;;
    x86_64-unknown-linux-musl) linux_intel=${digest} ;;
    aarch64-unknown-linux-musl) linux_arm=${digest} ;;
    *)
      printf 'unknown target %s\n' "${target}" >&2
      exit 1
      ;;
  esac
done

# Each url is rewritten in place and the sha256 line under it takes the checksum
# of the archive that url names. A formula that does not hold three of each is
# not the shape this script knows how to edit, so it fails rather than half
# bumping.
# shellcheck disable=SC2016
awk -v version="${version}" \
  -v darwin="${darwin}" \
  -v linux_intel="${linux_intel}" \
  -v linux_arm="${linux_arm}" '
BEGIN {
  digest["aarch64-apple-darwin"] = darwin
  digest["x86_64-unknown-linux-musl"] = linux_intel
  digest["aarch64-unknown-linux-musl"] = linux_arm
  urls = 0
  sums = 0
}
/^[[:space:]]*url "/ {
  target = ""
  for (candidate in digest) {
    if (match($0, "bay-[^/]*-" candidate "[.]tar[.]gz")) {
      target = candidate
    }
  }
  if (target != "") {
    sub("releases/download/v[^/]+/", "releases/download/v" version "/")
    sub("bay-[^/]*-" target "[.]tar[.]gz", "bay-" version "-" target ".tar.gz")
    pending = target
    urls++
  }
}
/^[[:space:]]*sha256 "/ {
  if (pending != "") {
    sub(/"[0-9a-f]+"/, "\"" digest[pending] "\"")
    pending = ""
    sums++
  }
}
{ print }
END {
  if (urls != 3 || sums != 3) {
    printf "rewrote %d urls and %d checksums, but the formula is expected to hold 3 of each\n", urls, sums > "/dev/stderr"
    exit 1
  }
}
' "${formula}" >"${work}/formula.rb"

mv "${work}/formula.rb" "${formula}"

git --no-pager diff -- "${formula}"

if [[ ${DRY_RUN:-} == 1 ]]
then
  printf 'dry run: %s is rewritten in the working tree and nothing was committed\n' "${formula}"
  exit 0
fi

branch="bump-${version}"
open=$(gh pr list --state open --head "${branch}" --json number --jq length)
if [[ ${open} != 0 ]]
then
  printf 'a pull request bumping %s is already open\n' "${version}"
  exit 0
fi

git switch --create "${branch}"
git add -- "${formula}"
git commit --message "Bump bay to ${version}"
# Every run rebuilds this branch from the formula, so an attempt at the same
# version that stopped before opening its pull request is replaced rather than
# blocking the next one. The lease is the tip fetched here, so a push that landed
# in between is not overwritten.
if git ls-remote --exit-code --heads origin "${branch}" >/dev/null 2>&1
then
  git fetch --quiet origin "+refs/heads/${branch}:refs/remotes/origin/${branch}"
  git push --force-with-lease origin "${branch}"
else
  git push origin "${branch}"
fi

body="${work}/body.md"
cat >"${body}" <<BODY
Bumps bay from ${current} to ${version}.

Every url and sha256 pair was rewritten from the archives the release published,
so this covers the macOS pair and both Linux pairs. Each checksum is the sha256
of the archive its url names, computed after downloading it from the release.

- \`bay-${version}-aarch64-apple-darwin.tar.gz\`
- \`bay-${version}-x86_64-unknown-linux-musl.tar.gz\`
- \`bay-${version}-aarch64-unknown-linux-musl.tar.gz\`

Release notes: https://github.com/Errorific/Workbay/releases/tag/v${version}
BODY

gh pr create --title "Bump bay to ${version}" --body-file "${body}"
