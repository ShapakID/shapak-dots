#!/bin/bash
h=$(date +%H)
if [ "$h" -ge 5 ] && [ "$h" -lt 10 ]; then
  icon="☀"
elif [ "$h" -ge 10 ] && [ "$h" -lt 17 ]; then
  icon="☀️"
elif [ "$h" -ge 17 ] && [ "$h" -lt 19 ]; then
  icon="🌇"
else
  icon="☾"
fi
echo "$icon  $(LC_ALL=id_ID.UTF-8 date +'%A, %d %B %Y') · $(date +%H:%M:%S)"
