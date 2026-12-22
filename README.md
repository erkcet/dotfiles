# Afterglow

My macOS dotfiles for Ghostty and zsh. A sunset when the terminal opens, a compact prompt while I work.

![Afterglow preview with a pixel sunset, a GLOW wordmark and sample Mac details](docs/afterglow.png)

The preview uses sample data. The installer draws a wordmark from the first five letters of your local username. The shell reads the hardware, hostname and date locally. Narrow panes get a single line.

## Install on a Mac

Use the standard macOS zsh login shell. Install [Ghostty](https://ghostty.org/) in Applications and JetBrains Mono Nerd Font. With Homebrew, the included Brewfile installs both.

```sh
git clone https://github.com/erkcet/dotfiles.git
cd dotfiles
brew bundle --file=Brewfile  # Skip if both dependencies are installed.
./install.sh
```

Quit and reopen Ghostty when your sessions are finished. Run `afterglow` to redraw the welcome screen or press **Control-L** to clear it. To choose another wordmark, run `AFTERGLOW_NAME=GLOW ./install.sh`. The artwork supports A–Z and falls back to GLOW if there are no matching letters.

### Where things live

The installer copies the profile to `~/Library/Application Support/com.mitchellh.ghostty/`. It replaces only `config.ghostty` and the `Afterglow/` directory there, saving the originals first. The checkout can move or be deleted afterwards.

Ghostty uses its own startup files to load your usual zsh configuration, aliases and history before applying the prompt. Keep your personal aliases and credentials outside this repository. The installer leaves Apple Terminal, SSH and Git settings alone.

- [Ghostty settings](macos/ghostty/config.ghostty) control the palette, cursor and 12 pt font. The target is **110 columns × 60 rows**. Ghostty 1.4 opened at that size with 104 × 59 configured and the included padding. Run `stty size` to check your display. It prints rows first.
- [The prompt](macos/ghostty/Afterglow/afterglow.zsh) shows failures, exit codes and elapsed time for commands taking at least three seconds. An existing Oh My Zsh installation supplies Git branch and dirty status. Plain zsh works too.
- [The lettering](macos/wordmark.awk) is generated once per install. To customize the profile, edit the source files and run the installer again.

### Optional macOS defaults

Run `swift macos/defaults.swift` to inspect the current handlers. With the Xcode Command Line Tools installed, the command below sets Ghostty as the default for Unix executables and Finder’s `.command` files. macOS may ask for confirmation. Each change applies independently.

```sh
swift macos/defaults.swift --apply
```

These preferences are separate from the profile snapshots. To change either association later, select a matching file in Finder, open **Get Info → Open with**, choose an app and click **Change All**.

## Restore or uninstall

Every install and restore prints an undo command. Use the first snapshot to return to the state before Afterglow, or a later one to reverse an update.

```sh
ls "$HOME/Library/Application Support/com.mitchellh.ghostty/Afterglow-backups"
./install.sh --restore snapshot-XXXXXXXX  # Substitute the actual snapshot name.
```

On a clean first install, restoring the original snapshot removes the two installed entries. Backups stay local. Restore never removes Homebrew packages.

## Test

Run `./tests/smoke.sh` on macOS with Ghostty installed. It uses a temporary home directory to check startup, both layouts, upgrades, symlinks and rollback.

## Previous Raspberry Pi setup

The [last Raspberry Pi version](https://github.com/erkcet/dotfiles/tree/e53297d0e683b86c571e0d216b0ba8e9ece34e06) remains in Git history. If a Pi still uses symlinks into that checkout, keep it at that revision. Updating that checkout to the macOS version would break those links.
