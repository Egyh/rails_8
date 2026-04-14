#!/bin/bash
set -e

# RailsのPID削除（超重要）
rm -f /app/tmp/pids/server.pid

exec "$@"
