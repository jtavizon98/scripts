# completion for tzync

_tzync() {
    local cur prev words cword
    _init_completion || return

    if [[ "$prev" == "--config" ]]; then
        _filedir json
        return
    fi

    local command=""
    local i
    for ((i=1; i<cword; i++)); do
        case "${words[i]}" in
            list|diff|copy|sync)
                command="${words[i]}"
                break
                ;;
        esac
    done

    if [[ -z "$command" ]]; then
        COMPREPLY=($(compgen -W "--config list diff copy sync" -- "$cur"))
        return
    fi

    case "$command" in
        list)
            COMPREPLY=()
            ;;
        diff|copy|sync)
            local config_args=()
            for ((i=1; i<cword; i++)); do
                if [[ "${words[i]}" == "--config" && $((i + 1)) -lt $cword ]]; then
                    config_args=(--config "${words[i+1]}")
                    break
                fi
            done
            local profiles options
            profiles=$(tzync "${config_args[@]}" list --names-only 2>/dev/null)
            options="--config"
            if [[ "$command" == "copy" || "$command" == "sync" ]]; then
                options="$options -v --verbose"
            fi
            COMPREPLY=($(compgen -W "$options $profiles" -- "$cur"))
            ;;
    esac
}

complete -F _tzync tzync
