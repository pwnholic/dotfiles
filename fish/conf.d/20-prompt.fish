# Starship prompt. The tier helpers live in functions/__starship_*.fish;
# fish_prompt stays here because it must override starship's init function.
if not status is-interactive
    return 0
end

command -q starship; or return 0
command starship init fish | source

# Tiers, widest first: full, compact, minimal, tiny, micro, nano.
set -g __starship_tiers full compact minimal tiny micro nano

# Starting tier from the column count. A wide tier can still overflow (a tree
# with many manifests carries dozens of language badges), so fish_prompt
# verifies the render and steps down from here.
# Same body as the init script's fish_prompt, plus the tier choice. fish expands
# $status and $pipestatus before running a command, so capture them first.
function fish_prompt
    switch "$fish_key_bindings"
        case fish_hybrid_key_bindings fish_vi_key_bindings fish_helix_key_bindings
            set STARSHIP_KEYMAP "$fish_bind_mode"
        case '*'
            set STARSHIP_KEYMAP insert
    end

    set STARSHIP_CMD_PIPESTATUS $pipestatus
    set STARSHIP_CMD_STATUS $status
    set STARSHIP_DURATION "$CMD_DURATION$cmd_duration"

    __starship_set_job_count

    if contains -- --final-rendering $argv; or test "$TRANSIENT" = 1
        if test "$TRANSIENT" = 1
            set -g TRANSIENT 0
            printf \e\[0J
        end
        if type -q starship_transient_prompt_func
            starship_transient_prompt_func --terminal-width="$COLUMNS" --status=$STARSHIP_CMD_STATUS --pipestatus="$STARSHIP_CMD_PIPESTATUS" --keymap=$STARSHIP_KEYMAP --cmd-duration=$STARSHIP_DURATION --jobs=$STARSHIP_JOBS
        else
            printf "\e[1;32m>\e[0m "
        end
        return
    end

    set -l tier (__starship_tier)
    # string collect keeps the two prompt lines in one value; without it the
    # command substitution splits on the newline and the lines run together.
    set -l prompt (__starship_render $tier | string collect)
    # Starship is the last word on what fits, but it cannot shorten a line, so
    # ask for the next tier down when the render is too wide. nano always fits.
    while not __starship_fits $prompt
        set -l index (contains -i -- $tier $__starship_tiers)
        test -n "$index"; and test "$index" -ge (count $__starship_tiers); and break
        if test -n "$index"
            set tier $__starship_tiers[(math $index + 1)]
        else
            set tier $__starship_tiers[1]
        end
        set prompt (__starship_render $tier | string collect)
    end
    printf '%s' "$prompt"
end

# The timing block lives on line 1 after $fill, so a right prompt would only
# cost a second starship run.
functions -e fish_right_prompt
