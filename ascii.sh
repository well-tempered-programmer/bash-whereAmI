#===================================================================================================
# file:        ascii.sh
# created:     2026 December 30
# author:      Well-Tempered Programmer
# description: Functions for converting between ascii codes and strings. 
# uses:        These functions do not depend on any other files.
#===================================================================================================


# To import the functions in this file:
# source ./ascii.sh

if ((0)); then
  # Use these commands to test the functions in this file.
  # Replace the directory with the one where this file is stored. 
  cd ~/2026-docs/20261230-whereami/repo    
  ./ascii.sh
fi

# Functions in this file:
#    ascii_to_string
#    string_to_ascii

#---------------------------------------------------------------------------------------------------
# ascii_to_string
#---------------------------------------------------------------------------------------------------
# ARGUMENTS:  One or more numbers, or strings with numbers separated by whitespace.
#        
# OUTPUT
# The numbers are converted from ascii codes to characters, and printed to stdout.
# This includes null characters.
#---------------------------------------------------------------------------------------------------
function ascii_to_string
{
  declare -a ascii_codes
  declare y=""

  
  
    #A1[0]="^declare -([a-zA-Z]*)-? ${A1[$1]}(=?)(.*)$"
    #if [[ $(declare -p "${A1[$1]}" 2>&1) =~ ${A1[0]} ]]; then
  
  # Parse the ascii codes into array elements.
  read -ra ascii_codes <<< "${@}"
  
  declare i     # loop index
  declare n     # array length
  declare char  # 
  declare octal # ascii code converted into an octal number
  n=${#ascii_codes[@]}
  #echo "n=$n" >&2
  for ((i=0; i<n; i++)); do
    printf -v octal "%03o" "${ascii_codes[i]}"
    #echo "octal=$octal" >&2
    y+="\\$octal"
  done
  printf "$y"
  return 0
} # End of ascii_to_string().


#---------------------------------------------------------------------------------------------------
# ascii_utiliites_delete_variables
#---------------------------------------------------------------------------------------------------
# Deletes variables.
#
# The arguments are list of zero or more variable names.
#---------------------------------------------------------------------------------------------------
function ascii_utilities_delete_variables
{
  unset "${@}"
} # End of ascii_utiliites_delete_variables().
      
#---------------------------------------------------------------------------------------------------
# string_to_ascii
#---------------------------------------------------------------------------------------------------
# Converts a string to an array of ascii codes (numeric).
#
# ARG1:  String to convert.
# ARG2:  Name of output array.  Should already be declared as an array.
#---------------------------------------------------------------------------------------------------
function string_to_ascii
{
  declare i
  declare x="$1"
  declare n=${#x}

  # If the output array is named "y", then we store the output in y, which is the output array in the caller's namespace.
  # If the output array is not named "y", then we declare y as a local array, and store the output in it.  
  if [[ "$2" != "y" ]]; then
    declare -a y
  fi
    
  for ((i=0; i<n; i++)); do
    printf -v y[i] "%d" "'${x:i:1}" # Converts one character to ascii code.
  done
 
  if [[ "$2" != "y" ]]; then
    # Delete the local variables, so that we can write to the output variable, even if it is named i, n, or x.
    ascii_utilities_delete_variables i x n    
    eval "$2=( ${y[@]} )"
  fi
  return 0    
} # End of string_to_ascii().

#===================================================================================================
# TEST CODE
#===================================================================================================

if [[ "${BASH_SOURCE[0]}" != "${0}" ]]; then
  : # Script was invoked with source command, so don't run test code.
else
  # Script was invoked without source command, so we will run the test code.

  #-------------------------------------------------------------------------------------------------
  # test_ascii_to_string
  #-------------------------------------------------------------------------------------------------
  function test_ascii_to_string
  {
    echo "Starting ${FUNCNAME[0]}()."
    declare x1 x2 x3 y
    x1="65 66 67"
    x2="68 69 70"
    x3="71"
    
    y="$(ascii_to_string $x1 "$x2" $x3)"
    declare -p y
    if [[ "$y" == "ABCDEFG" ]]; then
      echo "Test passed in ${FUNCNAME[0]}."
    else
      echo "Test failed in ${FUNCNAME[0]}."
    fi
  } # End of test_ascii_to_string().

  #-------------------------------------------------------------------------------------------------
  # test_string_to_ascii
  #-------------------------------------------------------------------------------------------------
  function test_string_to_ascii
  {
    echo "Starting ${FUNCNAME[0]}()."
    declare x
    x="ABCDEFG"

    declare -a y
    string_to_ascii "$x" y
    declare -p y    
    if [[ "$(declare -p y)" == "declare -a y=([0]=\"65\" [1]=\"66\" [2]=\"67\" [3]=\"68\" [4]=\"69\" [5]=\"70\" [6]=\"71\")" ]]; then
      echo "Test passed in ${FUNCNAME[0]}()".
    else
      echo "Test failed in ${FUNCNAME[0]}()".
    fi
    
    declare -a z
    string_to_ascii "$x" z
    #declare -p z    
    if [[ "$(declare -p z)" == "declare -a z=([0]=\"65\" [1]=\"66\" [2]=\"67\" [3]=\"68\" [4]=\"69\" [5]=\"70\" [6]=\"71\")" ]]; then
      echo "Test passed in ${FUNCNAME[0]}()".
    else
      echo "Test failed in ${FUNCNAME[0]}()".
    fi
    
    declare -a i
    string_to_ascii "$x" i
    #declare -p i    
    if [[ "$(declare -p i)" == "declare -a i=([0]=\"65\" [1]=\"66\" [2]=\"67\" [3]=\"68\" [4]=\"69\" [5]=\"70\" [6]=\"71\")" ]]; then
      echo "Test passed in ${FUNCNAME[0]}()".
    else
      echo "Test failed in ${FUNCNAME[0]}()".
    fi
    
  } # End of test_string_to_ascii().

  #--------------------------------  
  # Invoke test functions.   
  #-----------------------------
  test_ascii_to_string
  test_string_to_ascii
fi
# End of test code.

