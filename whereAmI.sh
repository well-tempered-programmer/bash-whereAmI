#===================================================================================================
# file:        whereAmI.sh
# author:      Well-Tempered Programmer
# created:     2026 November 09
# description: Diagnostic output for debugging.
#===================================================================================================

#===================================================================================================
# USER DOCUMENTATION
#===================================================================================================
#
# Functions in this file:
#   whereAmI()
#   print_full_call_stack()
#

# Use this to run self-tests.
if ((0)); then
  cd ~/2026-docs/20261230-whereami/repo
  ./whereAmI.sh
fi

#===================================================================================================
# FUNCTION DEFINITIONS
#===================================================================================================

#---------------------------------------------------------------------------------------------------
# whereAmI
#---------------------------------------------------------------------------------------------------
# Prints call stack.
# The arguments are optional, unordered keywords.  Some are followed by a value.
#
# KEYWORDS, STACK SELECTION
# show     <value>:   Number of stack levels to report, or "all".  Default 1.
# skip     <number>:  Skip reporting the specified number of levels.  Set this to 1 if you want
#                     to skip reporting the caller of whereAmI, and report its caller instead.
#
# KEYWORDS, ALTERNATE OUTPUTS
# file     <number>: Print the filename at the specified stack level relative to the current 
#                    function (after skipped levels).
# barefile <number>: Prints bare filename.
# function <number>: Print the function name at the specified stack level relative to the current 
#                    function (after skipped levels).  
#                    0 for the caller of whereAmI, 1 for its caller, etc.
# levels:            Print the number of stack levels.
# line     <number>: Print the line number at the specified stack level relative to the current 
#                    function (after skipped levels).
#
# KEYWORDS, DEBUGGING AIDS
# if       <value>:  If the value is 0 or empty, this function does nothing.
# keyboard:          Wait for user to type commands, execute them, until user types "resume".
# pause    <number>: Pause for specified number of seconds.
# print    <string>: Print the specified string, after the call stack.
#
# EXAMPLES
# whereAmI
# whereAmI print "x=$x"
# whereAmI if $verbose
# whereAmI skip 1 show all pause 30
# echo "Currently in $(whereAmI function 0)."
#
# FUTURE IMPROVEMENTS
# None.
#---------------------------------------------------------------------------------------------------
function whereAmI
{
  #-------------------------------------------------------------------------------------------------
  # declare variables
  #-------------------------------------------------------------------------------------------------
  #echo "Starting whereAmI(), these are the args: $*"
  
  # argments, stack selection
  declare show_arg=1
  declare skip_arg=0 
  
  # arguments, alternate outputs
  declare barefile_arg=""
  declare file_arg=""
  declare function_arg=""
  declare levels_arg=""
  declare line_arg=""

  # arguments, debugging aids
  declare if_arg=0
  declare keyboard_arg=0
  declare pause_arg=0
  declare print_arg=""

  # local variables
  declare current_arg
  declare num_levels  # Number of stack levels available.
  declare line func file barefile # Stack values.
  declare done_loop
  declare i
  
  #-------------------------------------------------------------------------------------------------
  # parse arguments
  #-------------------------------------------------------------------------------------------------
  num_levels=${#FUNCNAME[@]}
  while (($# > 0)); do
    current_arg="$1"
    shift 1
    case "$current_arg" in
      if)       if_arg="$1";       shift;;
      skip)     skip_arg="$1";     shift;;
      show)     show_arg="$1";     shift;;
      pause)    pause_arg="$1";    shift;;
      keyboard) keyboard_arg=1          ;;
      print)    print_arg="$1";    shift;;
      function) function_arg="$1"; shift;;
      file)     file_arg="$1";     shift;;
      barefile) barefile_arg="$1"; shift;;
      line)     line_arg="$1";     shift;;
      *)        printf "Error in whereAmI, invalid argument \"$current_arg\"."
                printf "Called from ${FUNCNAME[1]}(), line ${BASH_LINENO[0]} ${BASH_SOURCE[1]}.\n"
                sleep 30
                exit 1;;
    esac
  done
  num_levels=${#FUNCNAME[@]}
  ((num_levels=num_levels-1)) # Don't count the level for whereAmI().

  #echo "show_arg=$show_arg"
  if [[ "$show_arg" == "all" ]]; then
    show_arg="$num_levels"
  fi
  #echo "show_arg=$show_arg"

  #--- ----------------------------------------------------------------------------------------------
  # enabling condition
  #-------------------------------------------------------------------------------------------------
  # Abort if there is an "if" condition.
  if [[ if_arg == "0" || -z "$if_arg" ]]; then
    return
  fi

  #-------------------------------------------------------------------------------------------------
  # alternate outputs
  #-------------------------------------------------------------------------------------------------
  # function name
  if [[ -n "$function_arg" ]]; then
     if ((function_arg < num_levels)); then
        printf "%s" "${FUNCNAME[function_arg+1]}"
     fi
  fi

  # source file
  if [[ -n "$file_arg" ]]; then
     if ((file_arg < num_levels)); then
        printf "%s" "${BASH_SOURCE[file_arg+1]}"
     fi
  fi

  # bare source filename
  if [[ -n "$barefile_arg" ]]; then
     if ((barefile_arg < num_levels)); then
        declare temp
        temp="${BASH_SOURCE[barefile_arg+1]}"
        temp="${temp##*/}"
        printf "%s" "$temp"
     fi
  fi

  # line number
  if [[ -n "$line_arg" ]]; then
     if ((line_arg < num_levels)); then
       printf "%s" "${BASH_LINENO[line_arg+0]}"
     fi
  fi
 
  # number of levels
  if [[ -n "$levels_arg" ]]; then
    printf "%s" "$((num_levels))"
  fi

  #-------------------------------------------------------------------------------------------------
  # print call stack
  #-------------------------------------------------------------------------------------------------
  if [[ -z "$function_arg" && -z "$file_arg" && -z "$line_arg" && -z "$barefile_arg" ]]; then
    declare n_indent=0
    declare i_indent
    
    for ((i=show_arg-1; i>=0; i--)); do  # Each iteration prints one level.
      if ((i + skip_arg < num_levels)); then  # Is the stack level in range?
        #echo "i=$i"
        line=${BASH_LINENO[i+skip_arg]}
        func=${FUNCNAME[i+skip_arg+1]}
        file=${BASH_SOURCE[i+skip_arg+1]}
        #for ((i_indent=0; i_indent<n_indent; i_indent++)); do
        #  printf " "
        #done
        printf " (%2d) " "$((num_levels-i-skip_arg-1))"
        ((n_indent++))
        printf "%s() line %d of %s" "$func" "$line" "$file"
        if [[ $i -gt 0 || -z $print_arg ]]; then
          printf "\n"   # Suppress newline for the last line, if we are going to print a caller-supplied message.
        else
          printf " "   # Space between stack entry and "print" argument.
        fi
      fi                                 # Is the stack level in range?
    done                               # Each iteration prints one level.
  fi


  #-------------------------------------------------------------------------------------------------
  # debugging aids
  #-------------------------------------------------------------------------------------------------
  if [[ -n "$print_arg" ]]; then
    printf "$print_arg\n"
  fi
  if [[ -n $pause_arg && "$pause_arg" -gt 0 ]]; then
    sleep "$pause_arg"
  fi
  #echo "In whereAmI, keyboard_arg=$keyboard_arg"
  
  if [[ -n "$keyboard_arg" && "$keyboard_arg" -gt 0 ]]; then
    declare done_loop=0
    printf "Enter bash commands.  Enter \"resume\" to continue the program.\n"
    while ((done_loop==0)); do
      printf "$ "
      read -r line
      if [[ "$line" == "resume" ]]; then
        done_loop=1
      else
        eval "$line"
      fi
    done
  fi
  return
} # End of whereAmI().


#---------------------------------------------------------------------------------------------------
# print_full_call_stack
#---------------------------------------------------------------------------------------------------
# Prints the full call stack.  No arguments.
#---------------------------------------------------------------------------------------------------
function print_full_call_stack
{
  declare n
  n=${#FUNCNAME[@]}
  declare i k filename
  declare s
  for ((i=0; i<n-1; i++)); do
    # Print "call stack" on the first line.
    if ((i==0)); then 
      printf "call stack: "
    else           
      printf "            "
    fi
    ((k=n-i-1))
    filename="$(whereAmI barefile $k)"
    #filename="$(basename $filename)"
    printf "%2d %-30s line %4d %-30s\n" $i "$(whereAmI function $k)()" "$(whereAmI line $k)" "$filename"  
  done
} # End of print_full_call_stack().


if [[ "${BASH_SOURCE[0]}" != "${0}" ]]; then
  #echo "This script was sourced."
  # The script was sourced.  Do not run test code.
  return
fi

#---------------------------------------------------------------------------------------------------
# test code
#---------------------------------------------------------------------------------------------------
echo "This script was invoked."
# The script was invoked directly.  Run test code.

function level1
{
  whereAmI
  printf "\n"
  level2
  whereAmI
  printf "\n"
}

function level2
{ 
  whereAmI pause 3
  printf "\n"
  level3
  whereAmI
  printf "\n"
}

function level3
{ 
  echo "whereAmI show all print \"\\n\""
  whereAmI show all print "\n"
  echo "whereAmI show all print \"\\n\" skip 1"
  whereAmI show all print "\n" skip 1
  printf "\n"
  print_full_call_stack
}

level1
# End of test code.

