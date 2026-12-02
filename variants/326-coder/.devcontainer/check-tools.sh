#!/usr/bin/env bash
# 326-check: print the version of every course tool, then start MongoDB,
# write and read a document as the course's dev user, and run a tiny
# Express-style HTTP server with Node. Every line should say "ok".
set -u
pass=0; fail=0
check() {
  local name="$1"; shift
  if out=$("$@" 2>&1 | tail -n 1); then
    printf '  ok    %-10s %s\n' "$name" "$out"; pass=$((pass+1))
  else
    printf '  FAIL  %-10s %s\n' "$name" "$out"; fail=$((fail+1))
  fi
}

echo "COMPSCI 326 workspace check"
check node     node --version
check npm      npm --version
check git      git --version
check gh       bash -c 'gh --version | head -n 1'
check curl     bash -c 'curl --version | head -n 1 | cut -d" " -f1-2'
check nano     bash -c 'nano --version | head -n 1'
check mongod   bash -c 'mongod --version | head -n 1'
check mongosh  mongosh --version

was_running=0; 326-db status >/dev/null 2>&1 && was_running=1
check db-start bash -c '326-db start | head -n 1'
check db-host  getent hosts mongo
check db-crud  mongosh --quiet "mongodb://dev:devpassword@mongo:27017/devdb?authSource=admin" --eval '
  const c = db.getSiblingDB("check326").checks;
  c.insertOne({ ok: 1, at: new Date() });
  const n = c.countDocuments();
  db.getSiblingDB("check326").dropDatabase();
  print("wrote and read " + n + " document as dev");'
(( was_running )) || 326-db stop >/dev/null 2>&1

check http     node -e '
  const http = require("http");
  const s = http.createServer((q, r) => r.end("hello 326")).listen(0, "127.0.0.1", async () => {
    const t = await (await fetch("http://127.0.0.1:" + s.address().port)).text();
    console.log("served and fetched: " + t); s.close();
  });'

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
