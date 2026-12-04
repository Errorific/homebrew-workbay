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

## About this formula

There is no bottle and nothing is compiled. The formula downloads the prebuilt
`aarch64-apple-darwin` archive from a Workbay release and installs the `bay`
binary from it. Homebrew verifies the archive against the `sha256` in the
formula, and because it fetches with `curl` the binary never receives the
`com.apple.quarantine` attribute that makes macOS refuse a browser download of
the same file.

Apple silicon macOS only, because that is the only macOS target Workbay
publishes. Linux and Intel macOS can use the archives or `cargo install --git`
described in the [Workbay README](https://github.com/Errorific/Workbay#installation).

The archives are not signed or notarised.

## Updating the formula

Each Workbay release needs the `url` and `sha256` in
[`Formula/bay.rb`](Formula/bay.rb) bumped. The version is read from the URL, so
those two lines are the whole change.

```console
$ version=0.2.0
$ curl -fsSL "https://github.com/Errorific/Workbay/releases/download/v${version}/SHA256SUMS" \
    | grep aarch64-apple-darwin
```

Then commit and push to `main`.

## Documentation

`brew help`, `man brew`, or [Homebrew's documentation](https://docs.brew.sh).
