# Jarn
A basic programming language made using bash with the simple functions. It taught me a lot about bash as a language while also making me hate bash.

## Requirements
- Bash 4 or newer (mapfiles)
- LF line endings (the gitattributes should do this already)

## Install and Run
**To install, run the command:**
    git clone https://github.com/Jarned-rs/Jarn
    cd Jarn
    chmod +x jarn.sh
    ./jarn.sh (either demo1.jarn or demo2.jarn)

## Screenshot
<img width="452" height="272" alt="Screenshot 2026-12-18 at 21 13 10" src="https://github.com/user-attachments/assets/b7590286-81a2-459f-92d5-a520e0341b3e" />

## Functions/Features
| Command | What it does | Example |
|---|---|---|
| `print text` | Shows text. Any word written `$name` is replaced by that variable's value. | `print Hello $name` |
| `set name value` | Stores a value in a variable. The value can contain `$variables`. | `set msg Hi $name` |
| `add name n` | Adds a whole number to a variable. | `add score 3` |
| `sub name n` | Subtracts a whole number. | `sub score 1` |
| `mul name n` | Multiplies. | `mul score 2` |
| `div name n` | Whole-number division (the remainder is dropped). | `div score 2` |
| `mod name n` | Remainder after division. | `mod score 4` |
| `ask name` | Reads a line typed by the user into a variable. | `ask name` |
| `repeat n` ... `end` | Runs the block `n` times. | `repeat 3` |
| `while a op b` ... `end` | Runs the block for as long as the comparison is true. | `while $x < 10` |
| `if a op b` ... `else` ... `end` | Runs one block or the other. `else` is optional. | `if $x == 5` |
| `exit` or `exit n` | Stops the program, with exit code 0 or `n`. | `exit 3` |

**Comparison Operators**
==, !=, <, >, <=, >=. Either side can be a plain value or a $variable. == and != compare text. The other four need whole numbers.

Blocks can be nested (if/else/while/repeat)

## How it works
 - "jarn.sh" loads the whole program into the an array with "mapfile", one line per slot.
 - "run" executes a range of lines. For a block, it calls itself on the lines inside it.
 - "find_end" finds the end that matches a block by counting depth
 - Variables live in an associative array
 - "value_of" turns a word into a value ($x becomes what x holds)
 - "expand_text" does the same but for a whole line of text
 - "fail" prints the error with the line number

 ## Limitations
 - Whole numbers only! (no decimals)
 - Two variables cannot be added/multiplied/ect.
 -  No user-definied functions and no "elif"
