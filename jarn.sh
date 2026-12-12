#!/usr/bin/env bash

#run command: ./jarn.sh tester.jarn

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

#saving variables in an associative array(ps hashtable)
declare -A vars

#reading a file
count=0
while IFS= read -r line; do
    count=$((count + 1))
    #printing
    read -r cmd args <<< "$line"
    #making the print function
    case "$cmd" in
        print) 
        if [[ ${args:0:1} == "$" ]]; then
            name="${args:1}"
            if [[ -v vars[$name] ]]; then
                echo ${vars[$name]}
            else
                echo "unknown variable: $name" >&2
            fi
        else
            echo "$args"
        fi
            ;;
        ""|"#"*)
            ;;
        set)
            read -r name value <<<"$args"
            vars[$name]="$value"
            ;;

        *)
            echo "unknown command: $cmd" >&2
            ;;
    esac
done < "$file"


