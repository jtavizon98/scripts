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
                            COMPREPLY=($(compgen -W "remote-host project home compute-host" -- "$cur"))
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
                            case "$host" in
                                remote-host) COMPREPLY=($(compgen -W "home remotej" -- "$cur")) ;;
                                compute-host) COMPREPLY=($(compgen -W "ptmp home myptmp" -- "$cur")) ;;
                                project) COMPREPLY=($(compgen -W "tools_root datadir home data_root tmp" -- "$cur")) ;;
                                home) COMPREPLY=($(compgen -W "home root" -- "$cur")) ;;
                            esac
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
