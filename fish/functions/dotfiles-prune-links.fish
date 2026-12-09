function dotfiles-prune-links -a repo -d "Remove broken symlinks into repo from the given directories"
    if test (count $argv) -lt 2
        echo "usage: dotfiles-prune-links <repo dir> <dir>..." >&2
        return 1
    end

    for dir in $argv[2..]
        test -d "$dir"; or continue
        for f in $dir/* $dir/.*
            # Only broken links that point into this repo: a file deleted or renamed there.
            if test -L "$f"; and not test -e "$f"; and string match -q -- "$repo/*" (readlink "$f")
                set_color yellow; echo "Removing $f (its target in $repo is gone)"; set_color normal
                rm "$f"
            end
        end
    end
end
