function dotfiles-symlink -d "Symlink dest -> src for an apply.fish, asking before replacing anything"
    # --overridden-by DIR: leave a working link into DIR alone (that repo's file wins).
    # --overrides DIR: replace a link into DIR without asking (this repo's file wins).
    argparse 'overridden-by=' 'overrides=' -- $argv; or return 1
    set -f src $argv[1]
    set -f dest $argv[2]
    if test -z "$src"; or test -z "$dest"
        echo "usage: dotfiles-symlink [--overridden-by DIR] [--overrides DIR] <absolute src> <dest>" >&2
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
        if set -q _flag_overridden_by; and string match -q -- "$_flag_overridden_by/*" "$existing"
            set_color cyan; echo "Skipping, $_flag_overridden_by overrides it with \"$existing\""; set_color normal
            return 0
        end
        if set -q _flag_overrides; and string match -q -- "$_flag_overrides/*" "$existing"
            set_color cyan; echo "Overriding \"$existing\" from $_flag_overrides"; set_color normal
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
