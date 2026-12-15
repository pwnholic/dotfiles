function omp --wraps=omp --description 'Run omp with provider API keys from gopass'
    with-secret \
        EXA_API_KEY=apikeys/deeptutor/exa \
        TAVILY_API_KEY=apikeys/deeptutor/exa \
        SURPLUS_OMP_KEY=apikeys/omp/surplus \
        -- omp $argv
end
