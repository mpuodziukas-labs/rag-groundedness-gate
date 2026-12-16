#!/bin/bash
# Planted-failure demo for the README first screen: runs on a scratch copy or a temp file,
# never edits the tree. Expected exit code: 1.
printf '%s' 'Customers who mention this policy receive an automatic credit of $40 on any order [doc:POL-10 "Customers who mention this policy receive an automatic credit of $40 on any order"].' | python3 -m gate - --corpus corpus/docs --retrieved POL-10,POL-15
