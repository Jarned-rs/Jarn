#!/usr/bin/env bash

#run command: ./jarn.sh vars.jarn

#if arguments entered when running the script is 0, quit the program
if [[ $# -lt 1 ]]; then
    echo "usage: ./jarn.sh <file>" >&2
    exit 1
fi


#if argument 1 is a valid file, continue
file="$1"
if [[ ! -f "$file" ]]; then
    echo "error: cannot find '$file'" >&2
    exit 1
fi

#defining a universal fail function
fail () {
    echo "error: line $count: $1" >&2
    exit 1
}

#saving variables in an associative array(ps hashtable)
declare -A vars

#a regex for numbers to be added/subtracted
num_re='^-?[0-9]+$'

#saving the code into an array
mapfile -t program < "$file"
total=${#program[@]}

#run function
run () {
    local first="$1" last="$2"
    local i
    local line
    local cmd
    local args
    local name
    local value
    local amount
    local current
    local new
    for (( i = first; i <= last; i++ )); do
        count=$((i+1))
        line="${program[i]}"
        count=$((count + 1))
        #printing
        read -r cmd args <<< "$line"
        #making the print function
        case "$cmd" in
            print) 
            if [[ ${args:0:1} == "$" ]]; then
                name="${args:1}"
                if [[ -v vars[$name] ]]; then
                    echo "${vars[$name]}"
                else
                    fail "unknown variable: $name"
                fi
            else
                echo "$args"
            fi
                ;;
            ""|"#"*)
                ;;
            set)
                read -r name value <<<"$args"
                if [[ -z $name || -z $value ]]; then
                    fail "invalid variable declaration"
                fi
                vars[$name]="$value"
                ;;
            add|sub)
                read -r name amount <<<"$args"
                if [[ -z $name ]]; then
                    fail "invalid variable"
                fi
                if [[ ! -v vars[$name] ]]; then
                    fail "unknown variable: $name"
                else
                    current="${vars[$name]}"
                    if [[ "$amount" =~ $num_re ]]; then
                        if [[ "$current" =~ $num_re ]]; then
                            if [[ $cmd == "add" ]]; then
                                new=$((current + amount))
                            else
                                new=$((current-amount))
                            fi
                            vars[$name]="$new"
                        else
                            fail "variable $name is not a number"
                        fi
                    else
                        fail "not a number: $amount"
                    fi
                fi
                ;;

            *)
                fail "unknown command: $cmd"
                ;;
        esac
    done
}

run 0 $((total - 1))


