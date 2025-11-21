#!/bin/bash
# A simple script to check if nginx is running.
if [ -z "$(ps -C nginx --no-header)" ]; then
  exit 1
fi
exit 0
