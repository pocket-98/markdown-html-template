#!/bin/bash

_help() {
    echo "usage: $0 <config.json> <main.file> [<supplement.file>...]"
    echo "$(basename $0): compile vars and templates into final output"
    echo "  1. reads in config.json variables"
    echo "  2. substitutes them into the supplemental files \${var}"
    echo "  3. inserts the substituted supplemented files into the final main file <sub.f>"
}

check_args() {
    if [ $# -lt 3 ]; then
        echo "error: please provide config, main file, and supplemental files"
        _help
        exit 1
    fi

    if ! which jq > /dev/null; then
        echo "error: couldnt find utility 'jq'. please install it"
        exit 1
    fi

    if [ ! -f "${config}" ]; then
        echo "error: config file '${config}' doesn't exist"
        _help
        exit 1
    fi

    if [ ! -f "${main}" ]; then
        echo "error: main file '${main}' doesn't exist"
        _help
        exit 1
    fi

    for s in ${supplements[@]}; do
        if [ ! -f "${s}" ]; then
            echo "error: supplement file '${s}' doesn't exist"
            _help
            exit 1
        fi
    done
}

print_supplement() {
    while IFS="" read -e line; do
        inside_var=$(grep -Eo "\\$\{[^\}]+\}" <<< "${line}")
        if [ -n "${inside_var}" ]; then
            for ivar in ${inside_var}; do
                _var=$(echo -e "$ivar" | cut -d'{' -f2 | cut -d'}' -f1)
                repl=$(jq -r ".${_var}" < "${config}")
                line=$(echo -e "${line}" | sed "s&${ivar}&${repl}&g")
            done
            echo -e "$line"
        else
            echo -e "${line}"
        fi
    done < "${@}"
}

print_main() {
    while IFS="" read -e line; do
        inside_tag=$(grep -Eo "<[^>]+/.{0,1}>" <<< "${line}")
        if [ -n "${inside_tag}" ]; then
            found=false
            for s in ${supplements[@]}; do
                inside_tag=$(grep -Eo "<[^>]{0,2}${s}/.{0,1}>" <<< "${line}")
                #TODO replace part of the line instead of whole line
                if [ -n "${inside_tag}" ]; then
                    found=true
                    print_supplement "${s}"
                fi
            done
            if ! ${found}; then
                echo -e "${line}"
            fi
        else
            echo -e "${line}"
        fi
    done < "${main}"
}

config=$1
main=$2
supplements=${@:2}

check_args $@
print_main
