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

#finding the value of ____ to be used in selection
value_of () {
    local name
    if [[ ${1:0:1} == "$" ]]; then
        name=${1:1}
        if [[ -z "$name" || -z "${vars[$name]+_}" ]]; then
            fail "unknown variable $name"
        else
            result=${vars[$name]}
        fi
    else
        result=$1
    fi
}

condition () {
    local left="$1" op="$2" right="$3"
    local a b
    matched="no"
    case "$op" in
        "=="|"!="|"<"|">"|"<="|">=")
        ;;
        *)
            fail "operation needs valid op"
        ;;
    esac
    value_of "$left"
    a="$result"
    value_of "$right"
    b="$result"
    if [[ "$op" != "==" && "$op" != "!=" ]]; then
        if [[ ! "$a" =~ $num_re ]]; then
            fail "$a is not a number"
        fi
        if [[ ! "$b" =~ $num_re ]]; then
            fail "$b is not a number"
        if
    fi
    if [[ "$op" == "==" && "$a" == "$b" ]]; then
        matched="yes"
    fi
    if [[ "$op" == "!=" && "$a" != "$b" ]]; then
        matched="yes"
    fi
    if [[ "$op" == "<" && "$a" -lt "$b" ]]; then
        matched="yes"
    fi
    if [[ "$op" == ">" && "$a" -gt "$b" ]]; then
        matched="yes"
    fi
    if [[ "$op" == "<=" && "$a" -le "$b" ]]; then
        matched="yes"
    fi
    if [[ "$op" == ">=" && "$a" -ge "$b" ]]; then
        matched="yes"
    fi
}

expand_text () {
    local text="$1"
    local -a words
    local w
    local out=""
    read -ra words <<<"$text"
    for w in "${words[@]}"; do
        value_of "$w"
        if [[ -z "$out" ]]; then
            out="$result"
        else
            out="$out $result"
        fi
        done
        expanded="$out"
}

#find end function to allow multiple repeats/ifs within one repeat/if
find_end () {
    local start="$1" last="$2"
    local j
    local word
    local depth=1
    end_at=-1
    for (( j = start + 1; j <= last; j++ )); do
        read -r word _ <<<"${program[$j]}"
        case "$word" in
            repeat|if|while)
                depth=$((depth + 1))
            ;;
            end)
                depth=$((depth - 1))
            ;;
        esac
        if [[ $depth -eq 0 ]]; then
            end_at=$j
            break
        fi
    done
}

#find_else function to make allow "else"
find_else () {
    local start="$1" stop="$2"
    local j
    local word
    local depth="1"
    else_at="-1"
    for (( j = start + 1; j <= stop; j++ )); do
        read -r word _ <<<"${program[$j]}"
        case $word in
            repeat|if|while)
                depth=$((depth + 1))
            ;;
            end)
                depth=$((depth - 1))
            ;;
            else)
                if [[ $depth -eq 1 ]]; then
                    else_at=$j
                    break
                fi
            ;;
        esac
    done
}

#saving variables in an associative array(ps hashtable)
declare -A vars

#a regex for numbers to be added/subtracted
num_re='^-?[0-9]+$'
#a regex for no. loops
int_re='^[0-9]+$'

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
    local j
    local end_at
    local word
    local n
    local r
    local left
    local right
    local a
    local op
    local b
    local name
    local else_at
    local then_last
    local matched
    local input
    local loops
    for (( i = first; i <= last; i++ )); do
        count=$((i+1))
        line="${program[i]}"
        #printing
        read -r cmd args <<< "$line"
        #making the print function
        case "$cmd" in
            print) 
                expand_text "$args"
                echo "$expanded"
                ;;
            ""|"#"*)
                ;;
            set)
                read -r name value <<<"$args"
                if [[ -z  $name|| -z $value ]]; then
                    fail "invalid variable declaration"
                fi
                expand_text "$value"
                vars[$name]="$expanded"
                ;;
            add|sub|mod|div|mul)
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
                            case "$cmd" in 
                                add)
                                    new=$(($current + $amount))
                                ;;
                                sub)
                                    new=$(($current - $amount))
                                ;;
                                mul)
                                    new=$(($current * $amount))
                                ;;
                                div|mod)
                                    if [[ $amount -eq 0 ]]; then
                                        fail "can't divide by 0"
                                    fi
                                    if [[ "$cmd" == "div" ]]; then
                                        new=$(( $current / $amount ))
                                    else
                                        new=$(( $current % $amount ))
                                    fi
                                ;;
                            esac
                            vars[$name]="$new"
                        else
                            fail "variable $name is not a number"
                        fi
                    else
                        fail "not a number: $amount"
                    fi
                fi
                ;;
            repeat)
                read -r n _ <<<"$args"
                if [[ ! $n =~ $int_re ]]; then
                    fail "Invalid number entered"
                fi
                find_end "$i" "$last"
                if [[ $end_at -eq -1 ]]; then
                    fail "loop has no matching end"
                fi
                for (( r = 0; r < n; r++ )); do
                    run $((i + 1)) $((end_at -1))
                done
                i="$end_at"

            ;;
            end)
                fail "unexpected end"
            ;;
            if)
                read -r left op right _ <<<"$args"
                case "$op" in
                    "=="|"!="|"<"|">"|"<="|">=")
                    ;;
                    *)
                        fail "Selection needs valid op"
                    ;;
                esac
                find_end "$i" "$last"
                if [[ $end_at -eq -1 ]]; then
                    fail "if has no end"
                fi
                value_of "$left"
                a=$result
                value_of "$right"
                b=$result
                if [[ "$op" != "==" && "$op" != "!=" ]]; then
                    if [[ ! "$a" =~ $num_re ]]; then
                        fail "not a number: $a"
                    fi
                    if [[ ! "$b" =~ $num_re ]]; then
                        fail "not a number: $b"
                        fi
                fi
                matched="no"
                if [[ "$op" == "==" && "$a" == "$b" ]]; then
                    matched="yes"
                fi
                if [[ "$op" == "!=" && "$a" != "$b" ]]; then
                    matched="yes"
                fi

                if [[ "$op" == "<" && "$a" -lt "$b" ]]; then
                    matched="yes"
                fi
                if [[ "$op" == ">" && "$a" -gt "$b" ]]; then
                    matched="yes"
                fi
                if [[ "$op" == "<=" && "$a" -le "$b" ]]; then
                    matched="yes"
                fi
                if [[ "$op" == ">=" && "$a" -ge "$b" ]]; then
                    matched="yes"
                fi
                find_else "$i" $((end_at - 1))
                then_last=$((end_at - 1))
                if [[ $else_at -ne -1 ]]; then
                    then_last=$((else_at - 1))
                fi
                if [[ $matched == "yes" ]]; then
                    run $(($i + 1)) "$then_last"
                elif [[ $else_at -ne -1 ]]; then
                    run $(($else_at + 1)) $((end_at - 1))
                fi
                i=$end_at
            ;;
            ask)
                read -r name _ <<<"$args"
                if [[ -z $name ]]; then
                    fail "usage: ask <name>"
                fi
                if ! read -r -p "$name? " input; then
                    fail "no input"
                fi
                vars[$name]="$input"
            ;;
            else)
                fail "unexpected else"
            ;;
            while)
                read -r left op right _ <<<"$args"
                find_end "$i" "$last"
                if [[ end_at -eq -1 ]]; then
                    fail "while has no matching end"
                fi
                loops=0
                condition "$left" "$op" "$right" 
                while [[ "$matched" == "yes" ]]; do
                    loops=$((loops + 1))
                    if [[ $loops -gt 10000 ]]; then
                        fail "while ran more than 10000 times"
                    fi
                    run $((i + 1)) $((end_at - 1))
                    count=$((i + 1))
                    condition "$left" "$op" "$right"
                done
                i="$end_at"
            ;;
            exit)
                read -r n _ <<<"$args"
                if [[ -z "$n" ]]; then
                    exit 0
                fi
                if [[ ! "$n" =~ $int_re ]]; then
                    fail "exit needs a whole number"
                fi
                exit "$n"
            ;;
            *)
                fail "unknown command: $cmd"
                ;;
        esac
    done
}

run 0 $((total - 1))


