# bash-whereAmI
Debugging utilities for bash.

whereAmI
```
source ./whereAmI.sh  # Import function definitions.

function foo1
{
  whereAmI
  whereAmI print "Starting function."
  foo2
  whereAmI print "Returned from foo2()."
}

function foo2
{
  print_full_call_stack
}

foo1
```

