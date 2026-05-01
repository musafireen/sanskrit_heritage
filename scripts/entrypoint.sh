#!/usr/bin/env bash
set -euo pipefail

if [ ! -f "/heritage/Heritage_Platform/build-done" ]; then
    if [ ! -L "/heritage/Heritage_Platform/ZEN" ]; then
        ln -s ../zen/ML /heritage/Heritage_Platform/ZEN
    fi
    if [ ! -f "/heritage/Heritage_Platform/SETUP/xxx_config.txt" ]; then
        touch /heritage/Heritage_Platform/SETUP/xxx_config.txt
    fi
    if [ ! -L "/heritage/Heritage_Platform/SETUP/config" ]; then
        ln -s ./xxx_config.txt /heritage/Heritage_Platform/SETUP/config
    fi
    echo "Starting containerized Heritage build ..."
    /heritage/scripts/build-heritage.sh
    echo "Build completed. Keeping container alive for inspection."
    touch /heritage/Heritage_Platform/build-done
fi

exec tail -f /heritage/Heritage_Platform/build-done
