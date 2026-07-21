# completion for wyspr

_wyspr() {
    local cur prev words cword
    _init_completion || return

    if (( cword == 1 )); then
        COMPREPLY=($(compgen -W "record status --help" -- "$cur"))
        return
    fi

    local mode="${words[1]}"
    case "$mode" in
        record)
            case "$prev" in
                --output)
                    COMPREPLY=($(compgen -W "clipboard type" -- "$cur"))
                    return
                    ;;
                --app|--title)
                    COMPREPLY=()
                    return
                    ;;
            esac

            if [[ "$cur" == -* ]]; then
                COMPREPLY=($(compgen -W "--output --app --title -v --verbose --help" -- "$cur"))
            else
                COMPREPLY=($(compgen -W "toggle start stop" -- "$cur"))
            fi
            ;;
        status)
            COMPREPLY=($(compgen -W "--help" -- "$cur"))
            ;;
    esac
}

complete -F _wyspr wyspr
