# bash-whereAmI
Debugging utilities for bash.  `whereAmI()` has many options; see source file for details.

functions:  `whereAmI()  print_full_call_stack()  ascii_to_string()  string_to_ascii()`
```
# Usage Examples
source ./whereAmI.sh  # Import function definitions.
source ./ascii.sh

function foo1 { foo2; }
function foo2                      {
  whereAmI print "Inside foo2()."
  print_full_call_stack;           }
foo1
# output: ( 1) foo2() line 3 of main Inside foo2().
# output: call stack:  0 foo1()                         line    2 main
# output:              1 foo2()                         line    4 main               

ascii_to_string 65 66 67 68 10            # Outptut: ABCD\n
declare -a y
string_to_ascii "Hello" y; echo "${y[@]}" # Output:  72 101 108 108 111
```
