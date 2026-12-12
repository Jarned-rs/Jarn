#!/usr/bin/env bash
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

#reading a file
count=0
while IFS= read -r line; do
    count=$((count + 1))
    #printing
    read -r cmd args <<< "$line"
    #making the print function
    case "$cmd" in
        print) 
            echo "$args"
            ;;
        ""|"#"*)
            ;;
        *)
            echo "unknown command: $cmd" >&2
            ;;
    esac
done < "$file"


