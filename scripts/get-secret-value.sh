#!/bin/bash
kubectl get secret -n aa $1 -o json \
    | jq .data.$2 \
    | xargs echo \
    | base64 -d
