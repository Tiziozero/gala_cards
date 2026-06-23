#!/bin/bash
set -e
ygofab make
ygofab compose
ygofab sync
if [ "$#" == 1 ]; then
    if [ $1 == "run" ]; then
        ~/bin/edopro/EDOPro
    fi
fi
