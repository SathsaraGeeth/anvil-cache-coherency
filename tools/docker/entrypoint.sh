#!/usr/bin/env bash
set -euo pipefail

case "${1:-shell}" in
    shell) shift || true; exec bash "$@" ;;
    hwc) shift; exec hwc "$@" ;;
    formal) shift; cd /work/verification/formal/cache; exec make "$@" ;;
    simulation) shift; cd /work/verification/simulation; exec make "$@" ;;
    anvil) shift; cd /work/rtl_anvil; exec make "$@" ;;
    *) exec "$@" ;;
esac
