function clear --description 'Clear the screen and the scrollback buffer'
    # ED 2 clears the screen; ED 3 clears scrollback. Avoid RIS (ESC c), which
    # resets terminal modes other programs may rely on.
    printf '\e[H\e[2J\e[3J'
end
