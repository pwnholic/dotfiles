function __starship_render --description 'Render the starship prompt at a profile tier' --argument-names tier
    # No COLUMNS means no tier, and an empty --profile= is a starship error that
    # hides the whole prompt, so only pass the flag for a real non-full tier.
    set -l profile_args
    test -n "$tier"; and test "$tier" != full; and set profile_args --profile="$tier"
    command starship prompt --terminal-width="$COLUMNS" $profile_args --status=$STARSHIP_CMD_STATUS --pipestatus="$STARSHIP_CMD_PIPESTATUS" --keymap=$STARSHIP_KEYMAP --cmd-duration=$STARSHIP_DURATION --jobs=$STARSHIP_JOBS
end
