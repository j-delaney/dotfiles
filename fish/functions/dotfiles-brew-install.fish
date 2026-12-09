function dotfiles-brew-install -a file -d "brew install the packages in file (one per line) that aren't installed yet"
    if test -z "$file"
        echo "usage: dotfiles-brew-install <brew.txt>" >&2
        return 1
    end

    # `brew install` of an installed package prints a warning for each one; skip them instead.
    set -f installed (brew list -1)
    set -f missing
    for pkg in (string trim < $file | string match -v -r '^(#|$)')
        # A tap-qualified name (user/tap/name) is listed under its last part.
        contains -- (string replace -r '.*/' '' -- $pkg) $installed; or set -a missing $pkg
    end

    if test (count $missing) -eq 0
        set_color green; echo "All packages in $file are installed"; set_color normal
        return 0
    end
    brew install $missing
end
