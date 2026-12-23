#!/bin/bash

doubleDigit=$(acpi | grep -o "[0-9][0-9]*%")

if [ ${#doubleDigit} -gt 1 ]; then
	  echo "$doubleDigit"
else
	  doubleDigit=$(acpi | grep -o "[0-9]%")
	  echo "$doubleDigit"
fi
