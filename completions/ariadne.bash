# completion for ariadne

_ariadne() {
    local cur prev words cword
    _init_completion || return

    local command=""
    local i
    for ((i=1; i<cword; i++)); do
        case "${words[i]}" in
            list|show|record|connect)
                command="${words[i]}"
                break
                ;;
        esac
    done

    if [[ -z "$command" ]]; then
        COMPREPLY=($(compgen -W "--help list show record connect" -- "$cur"))
        return
    fi

    case "$command" in
        list)
            COMPREPLY=()
            ;;
        show|record|connect)
            local hosts options
            hosts=$(ariadne --_complete-hosts 2>/dev/null)
            options=""
            if [[ "$command" == "connect" ]]; then
                options="--last"
            elif [[ "$command" == "record" ]]; then
                options="all"
            fi
            COMPREPLY=($(compgen -W "$options $hosts" -- "$cur"))
            ;;
    esac
}

complete -F _ariadne ariadne
