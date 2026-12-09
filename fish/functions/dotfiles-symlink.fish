function dotfiles-symlink -a src dest -d "Symlink dest -> src for an apply.fish, asking before replacing anything"
    if test -z "$src"; or test -z "$dest"
        echo "usage: dotfiles-symlink <absolute src> <dest>" >&2
        return 1
    end

    mkdir -p (dirname "$dest")
    echo -n "Attempting to symlink $dest -> $src: "

    # Test -L before -e: -e is false for a broken symlink.
    if test -L "$dest"
        set -f existing (readlink "$dest")
        if test "$existing" = "$src"
            set_color green; echo "This symlink already exists, skipping!"; set_color normal
            return 0
        end
        if not test -e "$dest"
            set_color yellow; echo "Replacing broken symlink to \"$existing\""; set_color normal
            rm "$dest"; and ln -s "$src" "$dest"
            return
        end
        set_color red; echo "Symlink to \"$existing\" already exists at destination"; set_color normal
        # Remove the old link first: `ln` onto a symlink to a directory would write inside that directory.
        __dotfiles_symlink_confirm "Replace it?"; or return 0
        rm "$dest"; and ln -s "$src" "$dest"
    else if test -d "$dest"
        # Never `ln` onto a real directory: it would create the link inside it.
        set_color red; echo "Directory already exists at destination"; set_color normal
        __dotfiles_symlink_confirm "Move it to $dest.bak and link?"; or return 0
        rm -rf "$dest.bak"; and mv "$dest" "$dest.bak"; and ln -s "$src" "$dest"
    else if test -e "$dest"
        set_color red; echo "File already exists at destination"; set_color normal
        __dotfiles_symlink_confirm "Replace it?"; or return 0
        rm "$dest"; and ln -s "$src" "$dest"
    else
        set_color green; echo "No conflict found"; set_color normal
        ln -s "$src" "$dest"
    end
end

function __dotfiles_symlink_confirm -a question
    read -l -P "  $question [y/N] " reply
    string match -qi y -- $reply
end
