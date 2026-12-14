function anchor-use --description 'Install and activate an Anchor version: anchor-use VERSION|latest'
    if test (count $argv) -ne 1
        echo 'usage: anchor-use VERSION|latest' >&2
        return 2
    end
    command -q avm; or begin
        echo 'anchor-use: avm not found' >&2
        return 1
    end
    avm install $argv[1]; or return
    avm use $argv[1]
end
