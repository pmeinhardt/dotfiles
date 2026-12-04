# dotfiles

Your [dotfiles](https://dotfiles.github.io/) are how you personalize your system.

Here’s how I set up mine.

![screenshot](./screenshot.png)

## About 🔭

Everything’s built around topic areas. Each topic has its own directory.

There are a few special files in the hierarchy.

- **Brewfile**: Contains a list of tools for [Homebrew](https://github.com/Homebrew/brew) to install. You might want to edit this file before running any initial setup.
- **bin/**: Anything in here will get added to your `$PATH`.
- **topic/\*.zsh**: Files ending in `.zsh` get loaded into your environment.
- **topic/path.zsh**: Files named `path.zsh` are loaded first and are expected to set up `$PATH` or similar.
- **topic/completion.zsh**: Files named `completion.zsh` are loaded last and are expected to set up autocomplete.
- **topic/install.sh**: Files named `install.sh` are executed when you run `script/install`. To avoid being loaded automatically, their extension is `.sh`, not `.zsh`.
- **topic/\*.symlink**: Files named `*.symlink` get symlinked into your `$HOME`. This is so you can keep them versioned in your dotfiles repo while also making them available in your home directory.

## Installation 🪛

To get started, run:

```sh
# Clone this repository
git clone https://github.com/pmeinhardt/dotfiles.git ~/.dotfiles

# Change into the new directory
cd ~/.dotfiles

# Run the bootstrap script
./script/bootstrap
```

This will symlink the appropriate files to your home directory.

The `bin/dots` tool is a simple helper which installs dependencies, sets sane OS defaults, and so on.
Tweak and occasionally run `dots` to keep your environment fresh and up-to-date.

If you would like to install [Homebrew](https://github.com/Homebrew/brew) to an alternative location, e.g. `~/Developer/Homebrew`, do so before running the bootstrap script.

## Vim diagnostic snippets

The `// eslint` snippets populate editable rule lists from ALE diagnostics on the current line or the next line. If no rule codes are available, the trigger is left unchanged instead of disabling every rule. The `# sc` snippet (also available as `# shellcheck`) uses diagnostics from the next command when Neovim 0.12+ has the Tree-sitter `bash` parser installed; otherwise, it uses the next line. Prefer `# sc`: ShellCheck treats the unfinished `# shellcheck` trigger as an invalid directive. If no ShellCheck codes are available, fill in the bare `disable=` directive manually.

The underlying `diagnostics#codes(linter, first_line, last_line)` Vim function accepts an inclusive, 1-based line range and returns distinct codes for diagnostics that start within it. ALE runs asynchronously, so the snippets use its latest cached results, which may be stale while editing.

## Thanks 🙇

This project is adapted from [Zach Holman](https://github.com/holman)’s neat [dotfiles](https://github.com/holman/dotfiles), trimming down on parts and pulling in pieces from:

- [Carlos Alexandro Becker](https://github.com/caarlos0/dotfiles)
- [Gary Bernhardt](https://github.com/garybernhardt/dotfiles)
- [Gianni Chiappetta](https://github.com/gf3/dotfiles)
- [Jan Moesen](https://github.com/janmoesen/tilde)
- [Mathias Bynens](https://github.com/mathiasbynens/dotfiles)
- [Nick Nisi](https://github.com/nicknisi/dotfiles)
- [Tim Pope](https://github.com/tpope/tpope)
- and many more.

Special thanks to [Tim Pope](https://github.com/tpope/) for his excellent Vim plugins.
