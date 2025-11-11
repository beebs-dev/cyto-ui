#!/bin/bash
set -euo pipefail
cd $(dirname "$0")/..

restart() {
    kubectl rollout restart deployment -n aa aa-$1 || true
}

pushd base
    docker build -t thavlik/alignmentanalyzer-base:latest -f ./Dockerfile ../
popd

pushd acidsync
    docker build -t thavlik/acidsync:latest --push -f ./Dockerfile ../
    restart acidsync
popd

pushd gateway
    docker build -t thavlik/gateway:latest --push -f ./Dockerfile ../
    restart gateway
popd

#pushd keycloak
#    docker build -t thavlik/keycloak:latest --push .
#popd

pushd needlesv
    docker build -t thavlik/needlesv:latest --push -f ./Dockerfile ../
    restart needlesv
popd

pushd mirbasesv
    docker build -t thavlik/mirbasesv:latest --push -f ./Dockerfile ../
    restart mirbasesv
popd

pushd app
    docker build -t thavlik/alignmentanalyzer:latest --push .
    restart app
popd

watch -n 5 kubectl get pod -n aa

