#!/usr/bin/env bash
# This lab moved to lesson-05-rescue-the-slow-server. The old path still works.
exec bash "$(cd "$(dirname "$0")/../../.." && pwd)/lesson-05-rescue-the-slow-server/scripts/start_lab.sh" "$@"
