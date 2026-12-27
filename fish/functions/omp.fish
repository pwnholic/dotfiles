function omp --wraps=omp --description 'Run omp with provider API keys from gopass'
    with-secret \
        EXA_API_KEY=apikeys/deeptutor/exa \
        TAVILY_API_KEY=apikeys/deeptutor/exa \
        DEEPRELAY_API_KEY=apikeys/omp/deeprelay \
        -- omp $argv
end
