#!/usr/bin/env bash

function build {
    inko build --release && ./build/release/main
}

build
./build/release/main watch &
http_pid=$!

trap 'kill ${http_pid}; exit' INT

while inotifywait --recursive \
    --event modify \
    --event create \
    --event delete \
    --event move \
    -qq \
    --exclude '^\.\/(build|public)' \
    .
do
    build
done

wait "${http_pid}"
