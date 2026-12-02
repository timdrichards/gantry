#!/usr/bin/env bash
# 326-db: run MongoDB inside this workspace, on demand.
#
#   326-db start    start MongoDB (creates the dev user the first time)
#   326-db stop     stop it and free its memory
#   326-db status   is it running?
#   326-db shell    open mongosh on devdb   (also: mongo-dev)
#   326-db logs     follow the server log
#
# The connection string is the one the course has used all term:
#   mongodb://dev:devpassword@mongo:27017/devdb?authSource=admin
# `mongo` points at this workspace (127.0.0.1), so .env files written for
# the gantry dev container work unchanged.
#
# Lean on purpose: MongoDB only runs when you start it, listens only on
# 127.0.0.1, its cache is capped (MONGO_CACHE_GB, default 0.25 GB), its
# journal files are 10 MB instead of two preallocated 100 MB files, and
# its diagnostic data collection is off.
# Data lives in ~/project/.mongodb, which survives a workspace stop and
# start. Set MONGO_DIR to put it somewhere else.
set -uo pipefail

DIR="${MONGO_DIR:-$HOME/project/.mongodb}"
CACHE="${MONGO_CACHE_GB:-0.25}"
PORT=27017
USER_NAME=dev
USER_PASS=devpassword
URI="mongodb://${USER_NAME}:${USER_PASS}@127.0.0.1:${PORT}/devdb?authSource=admin"

ping() { mongosh --quiet --port "$PORT" --eval 'db.adminCommand({ping:1}).ok' >/dev/null 2>&1; }

add_host() {
  getent hosts mongo >/dev/null 2>&1 && return 0
  echo "127.0.0.1 mongo mongodb" | sudo tee -a /etc/hosts >/dev/null 2>&1 \
    || echo "326-db: could not add 'mongo' to /etc/hosts; use 127.0.0.1 in MONGODB_URI." >&2
}

start() {
  add_host
  if ping; then echo "MongoDB is already running."; return 0; fi
  mkdir -p "$DIR/data"
  local fresh=0
  [ -z "$(ls -A "$DIR/data" 2>/dev/null)" ] && fresh=1
  # A workspace stop can leave a stale lock; mongod refuses to start on it.
  if [ -f "$DIR/data/mongod.lock" ] && ! pgrep -x mongod >/dev/null; then
    rm -f "$DIR/data/mongod.lock"
  fi
  if ! mongod --dbpath "$DIR/data" --logpath "$DIR/mongod.log" --logappend \
       --bind_ip 127.0.0.1 --port "$PORT" --auth \
       --wiredTigerCacheSizeGB "$CACHE" \
       --wiredTigerEngineConfigString "log=(file_max=10MB,prealloc=false)" \
       --setParameter diagnosticDataCollectionEnabled=false \
       --quiet --fork >/dev/null; then
    echo "326-db: MongoDB did not start. Last lines of $DIR/mongod.log:" >&2
    tail -n 20 "$DIR/mongod.log" >&2
    return 1
  fi
  for _ in $(seq 1 30); do ping && break; sleep 0.5; done
  if (( fresh )); then
    # --auth with no users yet: MongoDB lets localhost create the first one.
    mongosh --quiet --port "$PORT" --eval \
      "db.getSiblingDB('admin').createUser({user:'${USER_NAME}',pwd:'${USER_PASS}',roles:['root']})" >/dev/null \
      && mongosh --quiet "$URI" /usr/local/share/326/mongo-init.js >/dev/null \
      || { echo "326-db: could not create the dev user." >&2; return 1; }
    echo "MongoDB is running (new database in $DIR)."
  else
    echo "MongoDB is running."
  fi
  echo "  MONGODB_URI=mongodb://dev:devpassword@mongo:27017/devdb?authSource=admin"
}

stop() {
  if ! pgrep -x mongod >/dev/null; then echo "MongoDB is not running."; return 0; fi
  mongod --shutdown --dbpath "$DIR/data" >/dev/null 2>&1 || pkill -x mongod
  echo "MongoDB stopped."
}

case "${1:-status}" in
  start)  start ;;
  stop)   stop ;;
  restart) stop; start ;;
  status) if ping; then echo "MongoDB is running ($DIR)."; else echo "MongoDB is not running. Start it with: 326-db start"; exit 1; fi ;;
  shell)  shift; ping || { echo "MongoDB is not running. Start it with: 326-db start" >&2; exit 1; }
          exec mongosh "$URI" "$@" ;;
  logs)   exec tail -f "$DIR/mongod.log" ;;
  hosts)  add_host ;;
  # Workspace start: add the hostname, and start MongoDB only when the
  # course turns that on (MONGO_AUTOSTART=1 in devcontainer.json).
  autostart) add_host; [ "${MONGO_AUTOSTART:-0}" = 1 ] && start; exit 0 ;;
  *) sed -n '2,10p' "$0"; exit 2 ;;
esac
