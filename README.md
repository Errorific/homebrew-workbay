# Errorific Workbay

## How do I install packages?

`brew install errorific/workbay/<package>`

You can also run `brew tap errorific/workbay` and then install by name.
If a formula and a cask share a name, use `brew install --cask` to select the cask.

Or, in a `brew bundle` `Brewfile`:

```ruby
tap "errorific/workbay"
brew "<formula>"
cask "<cask>"
```

## Documentation

`brew help`, `man brew` or check [Homebrew's documentation](https://docs.brew.sh).
