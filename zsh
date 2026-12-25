function _x() { 
    local cur prev
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
    COMPREPLY=()
    if [[ "$COMP_CWORD" -ne 1 ]]; then
        case $prev in
            --help|-h) ;;
        esac
    fi
    if [[ "$COMP_CWORD" -ne 1 ]]; then
        case ${COMP_WORDS[1]} in
            autocomplete)
                _x_autocomplete
                return
                ;;
            serve)
                _x_serve
                return
                ;;
            sub)
                _x_sub
                return
                ;;
            test)
                _x_test
                return
                ;;
        esac
    fi
    COMPREPLY=( $(compgen -W "--help -h autocomplete serve sub test" -- "$cur") )
}

function _x_autocomplete() { 
    if [[ "$COMP_CWORD" -ne 2 ]]; then
        case $prev in
            --help|-h) ;;
            --output|-o)
                if declare -F _filedir >/dev/null; then _filedir; else COMPREPLY+=( $(compgen -f -- "$cur") ); fi
                return
                ;;
            --quiet|-q) ;;
            --shell|-s)
                COMPREPLY+=( $(compgen -W "bash zsh" -- "$cur") )
                return
                ;;
        esac
    fi
    COMPREPLY=( $(compgen -W "--help -h --output -o --quiet -q --shell -s" -- "$cur") )
}

function _x_serve() { 
    if [[ "$COMP_CWORD" -ne 2 ]]; then
        case $prev in
            --help|-h) ;;
            --count|-n) ;;
            --output) ;;
            --é|-h) ;;
        esac
    fi
    COMPREPLY=( $(compgen -W "--help -h --count -n --output --é -h" -- "$cur") )
}

function _x_sub() { 
    if [[ "$COMP_CWORD" -ne 2 ]]; then
        case $prev in
            --help|-h) ;;
        esac
    fi
    if [[ "$COMP_CWORD" -ne 2 ]]; then
        case ${COMP_WORDS[2]} in
            test)
                _x_sub_test
                return
                ;;
        esac
    fi
    COMPREPLY=( $(compgen -W "--help -h test" -- "$cur") )
}

function _x_sub_test() { 
    if [[ "$COMP_CWORD" -ne 3 ]]; then
        case $prev in
            --help|-h) ;;
            --count|-n) ;;
            --output) ;;
            --é|-h) ;;
        esac
    fi
    COMPREPLY=( $(compgen -W "--help -h --count -n --output --é -h" -- "$cur") )
}

function _x_test() { 
    if [[ "$COMP_CWORD" -ne 2 ]]; then
        case $prev in
            --help|-h) ;;
            --count|-n) ;;
            --output) ;;
            --é|-h) ;;
        esac
    fi
    COMPREPLY=( $(compgen -W "--help -h --count -n --output --é -h" -- "$cur") )
}

complete -F _x x
