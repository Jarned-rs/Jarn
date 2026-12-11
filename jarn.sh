#!/bin/bash
#if arguments entered when running the script is 0, quit the program
if [[ $# -lt 1 ]]; then
    echo "usage: ./jarn.sh <name>" >&2
    exit 1
fi

echo "hello, $1"