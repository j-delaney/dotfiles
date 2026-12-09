function path-prefix -d "Truncate paths to their first N parts"
    if not string match -qr '^[0-9]+$' -- "$argv[1]"
        echo "Usage: path-prefix <n> [path...]" >&2
        echo "Reads paths from stdin if none are given" >&2
        return 1
    end

    set -f regex "^/?(?:[^/]+/){$argv[1]}"

    if set -q argv[2]
        set -f paths $argv[2..]
    else
        while read -l line
            set -a paths $line
        end
    end

    for p in $paths
        # Paths with N or fewer parts won't match, so print them whole
        string match -r -- $regex $p; or echo $p
    end
end
