# completion for hermes

_hermes() {
    local cur prev words cword
    _init_completion || return

    case $cword in
        1)
            COMPREPLY=($(compgen -W "bring drop list" -- "$cur"))
            ;;
        *)
            local mode="${words[1]}"
            case "$mode" in
                bring)
                    case "$prev" in
                        -a|--host_alias)
                            local hosts
                            hosts=$(hermes --_complete-hosts 2>/dev/null)
                            if [[ -n "$hosts" ]]; then
                                COMPREPLY=($(compgen -W "$hosts" -- "$cur"))
                            fi
                            return
                            ;;
                        -d|--directory)
                            local host=""
                            local i
                            for ((i=1; i<${#words[@]}-1; i++)); do
                                if [[ "${words[i]}" == "-a" || "${words[i]}" == "--host_alias" ]]; then
                                    host="${words[i+1]}"
                                    break
                                fi
                            done
                            if [[ -n "$host" ]]; then
                                local dirs
                                dirs=$(hermes --_complete-dirs "$host" 2>/dev/null)
                                if [[ -n "$dirs" ]]; then
                                    COMPREPLY=($(compgen -W "$dirs" -- "$cur"))
                                fi
                            fi
                            return
                            ;;
                        -l|--local_path)
                            _filedir
                            return
                            ;;
                        -r|--remote_path)
                            COMPREPLY=()
                            return
                            ;;
                    esac
                    COMPREPLY=($(compgen -W "-a -l -d -r --host_alias --local_path --directory --remote_path" -- "$cur"))
                    ;;
                drop)
                    case "$prev" in
                        -l|--local_path)
                            _filedir
                            return
                            ;;
                    esac
                    COMPREPLY=($(compgen -W "-l --local_path" -- "$cur"))
                    ;;
                list)
                    COMPREPLY=()
                    ;;
            esac
            ;;
    esac
}

complete -F _hermes hermes
