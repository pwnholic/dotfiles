function rgf --description 'Search file contents with ripgrep; type the query in fzf'
    command -q rg
    or begin
        echo 'rgf: ripgrep is not installed' >&2
        return 1
    end

    command -q fzf
    or begin
        echo 'rgf: fzf is not installed' >&2
        return 1
    end

    command -q bat
    or begin
        echo 'rgf: bat is not installed' >&2
        return 1
    end

    command -q nvim
    or begin
        echo 'rgf: nvim is not installed' >&2
        return 1
    end

    set -l initial (string join ' ' $argv)

    # Reload on every query change; an empty query keeps the list empty.
    set -l reload "sh -c '[ -z \"\$1\" ] || exec rg --line-number --column --no-heading --color=always --smart-case -- \"\$1\"' sh {q}"

    set -l fzf_opts --ansi --disabled --height=70% --query "$initial" --prompt 'rg> ' \
        --delimiter : --nth 4.. \
        --preview-window=right,55%,border-left \
        --preview 'bat --style=numbers --color=always --line-range {2}: -- {1}' \
        --bind "change:reload:$reload" \
        --bind 'enter:become(nvim +{2} {1})'

    if test -n "$initial"
        rg --line-number --column --no-heading --color=always --smart-case -- "$initial" |
            fzf $fzf_opts
    else
        # fzf needs one input row to stay open before the first query change.
        rg --line-number --column --no-heading --color=always --smart-case -- '.' |
            head -n 1 |
            fzf $fzf_opts
    end
end
