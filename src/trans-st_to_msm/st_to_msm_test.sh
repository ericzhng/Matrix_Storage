#! /bin/bash
#
octave st_to_msm_test.m > st_to_msm_test.txt
if [ $? -ne 0 ]; then
  echo "Run error."
  exit
fi
#
echo "Normal end of execution."
