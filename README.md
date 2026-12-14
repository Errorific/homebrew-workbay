# Homebrew Workbay

A Homebrew tap for [Workbay](https://github.com/Errorific/Workbay), which
provides the `bay` command.

## Install

```console
$ brew install Errorific/workbay/bay
```

Homebrew asks once whether to trust a third-party tap. Accepting is what allows
the formula to run.

Then install the bundled agent skills into `~/.agents`:

```console
$ bay skills install
```

### Supported platforms

| Platform | Archive in the formula |
|---|---|
| macOS on Apple silicon | `aarch64-apple-darwin` |
| Linux on x86_64 | `x86_64-unknown-linux-musl` |
| Linux on aarch64 | `aarch64-unknown-linux-musl` |

The Linux archives are linked statically against musl, so they do not depend on
the distribution's glibc.

Intel macOS is not supported, because Workbay does not publish that target. On
Intel macOS, install from source with `cargo install --git` as described in the
[Workbay README](https://github.com/Errorific/Workbay#installation).

## About this formula

There is no bottle and nothing is compiled. The formula downloads the prebuilt
archive for the platform from a Workbay release and installs the `bay` binary
from it. Homebrew verifies each archive against the `sha256` in the formula, and
because it fetches with `curl` the binary never receives the
`com.apple.quarantine` attribute that makes macOS refuse a browser download of
the same file.

The archives are not signed or notarised.

## Updating the formula

Each Workbay release needs every `url` and `sha256` in
[`Formula/bay.rb`](Formula/bay.rb) bumped, which is three pairs: one macOS
archive and two Linux ones. The version is read from the URL, so those lines are
the whole change.

```console
$ version=0.2.0
$ curl -fsSL "https://github.com/Errorific/Workbay/releases/download/v${version}/SHA256SUMS"
```

The tap's [Bump formula](.github/workflows/bump.yml) workflow runs daily and
opens a pull request with this change once a new Workbay release exists, so the
manual route is only needed if the automation fails. It rewrites all three pairs
from the published archives, because `brew bump` only knows how to rewrite the
top-level one.

## Documentation

`brew help`, `man brew`, or [Homebrew's documentation](https://docs.brew.sh).
