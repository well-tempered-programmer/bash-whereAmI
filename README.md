# bash-whereAmI
Debugging utilities for bash.

## whereAmI and print_full_call_stack
### Usage Example
```
source ./whereAmI.sh  # Import function definitions.
function foo1 { foo2; }
function foo2                      {
  whereAmI print "Inside foo2()."
  print_full_call_stack;           }
foo1
```
output:
```foo1
 ( 1) foo2() line 3 of main Inside foo2().
call stack:  0 foo1()                         line    2 main
             1 foo2()                         line    4 main               
```
## ascii.sh
### ascii_to_string
source ./ascii.sh
ascii_to_string 65  66 67 68 10

### string_to_ascii
declare -a y
string_to_ascii "Hello" y
declare -p y 

