#!/usr/bin/env fish

# Greatly inspired by https://github.com/dbalatero/dotfiles/blob/main/apply

set dotfiles_dir (realpath (dirname (status --current-filename)))
# Paths below are relative to the repo, wherever this is run from.
cd $dotfiles_dir; or exit 1

# Sourced rather than autoloaded: on a fresh machine they aren't linked yet.
# ~/stripe/dotfiles/apply.fish uses them too, through autoloading.
source fish/functions/dotfiles-symlink.fish
source fish/functions/dotfiles-prune-links.fish
source fish/functions/dotfiles-brew-install.fish

# DOTFILES_OVERRIDE names a repo whose same-named files win over this one's (set by
# ~/stripe/dotfiles/apply.fish when it runs this). Links into it are left alone.
set -l override_args
set -q DOTFILES_OVERRIDE; and set override_args --overridden-by (realpath $DOTFILES_OVERRIDE)

function symlink -a src destination -V override_args
    dotfiles-symlink $override_args "$dotfiles_dir/$src" "$destination"
end

# Links to files since deleted or renamed in this repo
dotfiles-prune-links $dotfiles_dir ~/.config/fish/functions ~/.config/fish/conf.d ~/.config/git ~/.hammerspoon ~/.config

# Fish
set_color --bold; echo "# Fish"; set_color normal
symlink fish/config.fish "$HOME/.config/fish/config.fish"
for f in fish/functions/*
    symlink $f "$HOME/.config/fish/functions/"(basename $f)
end
for f in fish/conf.d/*
    symlink $f "$HOME/.config/fish/conf.d/"(basename $f)
end

# Git
set_color --bold; echo "# Git"; set_color normal
symlink git/config "$HOME/.config/git/config"
symlink git/config.user "$HOME/.config/git/config.user"

# Karabiner: the whole directory. https://karabiner-elements.pqrs.org/docs/manual/misc/configuration-file-path/
set_color --bold; echo "# Karabiner"; set_color normal
symlink karabiner "$HOME/.config/karabiner"

# AeroSpace: https://nikitabobko.github.io/AeroSpace/guide#config-location
set_color --bold; echo "# AeroSpace"; set_color normal
symlink aerospace/aerospace.toml "$HOME/.config/aerospace/aerospace.toml"

# Hammerspoon
set_color --bold; echo "# Hammerspoon"; set_color normal
for f in hammerspoon/*
    symlink $f "$HOME/.hammerspoon/"(basename $f)
end

# Homebrew packages
dotfiles-brew-install brew.txt
