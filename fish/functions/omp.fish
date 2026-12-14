# omp resolves models.yml apiKey commands itself, where a gpg passphrase prompt
# cannot reach pinentry. Fetch the key here, in the shell, and hand it to omp
# through the environment instead of letting omp run gopass.
function __omp_exec --description 'Exec the real omp binary'
    command omp $argv
end

function omp --description 'Run omp with the provider API keys from gopass'
    with-secret EXA_API_KEY apikeys/deeptutor/exa \
        with-secret TAVILY_API_KEY apikeys/deeptutor/exa \
        with-secret SURPLUS_OMP_KEY apikeys/omp/surplus __omp_exec $argv
end
