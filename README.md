# Jarn
A basic programming language made using bash with the simple functions. It taught me a lot about bash as a language while also making me hate bash.

## Requirements
- Bash 4 or newer (mapfiles)
- LF line endings (the gitattributes should do this already)

## Install and Run
**To install, run the command:**
    `git clone https://github.com/Jarned-rs/Jarn`
    `cd Jarn`
    `chmod +x jarn.sh`
    `./jarn.sh (either demo1.jarn or demo2.jarn)`

## Screenshot
<img width="452" height="272" alt="Screenshot 2026-12-18 at 21 13 10" src="https://github.com/user-attachments/assets/b7590286-81a2-459f-92d5-a520e0341b3e" />

## Functions

- `print text`
- Shows the text in the display. Variables get replaced by their stored value. 
<br>  
- `set name value`
- Stores the value in the "name" variable
<br>   
- `add/sub/mul/div/mod name n`
- Adds, subtracts, multiplies, divides (dropped remainder) and gives remainder (mod)
<br>  
- `ask name` \
- Reads the input from the user and stores it in a variable
<br> 
- `repeat n` `end`
- Runs the block of code "n" amount of times
<br> 
- `while (comparison)` `end`
- Runs the block of code as long as the comparison is true
<br> 
- `if (comparison)` `else` `end`
- Runs the block if the comparison is true (else not needed every time)
<br>   
- `exit` `exit 1`
- Ends the program, the number assigns an exit code.
<br> 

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
 - No user-definied functions and no "elif"
