#!/usr/bin/env bash
docker rm -f nginx-deploy nginx1 nginx2 jenkins mongodb 2>/dev/null || true
[ "${1:-}" = "--all" ] && { docker volume rm jenkins_data jenkins_conf mongo_data; docker network rm bis_network; } || true
