# COMPSCI 326 on CICS Coder

The student workspace for COMPSCI 326: Web Programming on [CICS Coder](https://coder.cs.umass.edu), in the same style as `timdrichards/198c-coder`. A student signs in with UMass, clicks Start, opens VS Code in the browser, and has what the course uses: Node and npm, git and gh, MongoDB with the course's usual connection string, and VS Code set up for Express, EJS, Tailwind, HTMX and Jest.

It is the gantry 326 dev container (`variants/326/`) rebuilt for Coder. Coder builds dev containers with Envbuilder, which runs one container per workspace pod, with no Docker socket and no docker compose. Gantry runs MongoDB as a compose sidecar, so that part cannot work in Coder. Here MongoDB is installed in the image and runs inside the workspace, only when a student starts it.

## Lean by design

The pilot-cs326 workspace has 2 GiB. Measured in Docker with a 2 GiB limit on 2026-12-02:

| State | Memory |
| --- | --- |
| Workspace idle, MongoDB stopped | about 50 MB |
| MongoDB running (`mongod` resident) | about 140 to 150 MB more |
| MongoDB plus the sample Express app | about 310 MB in total |

- **MongoDB runs only when started** (`dc-up mongo`), and `dc-down` stops it and gives the memory back. Set `MONGO_AUTOSTART` to `1` in `devcontainer.json` to start it with every workspace instead.
- **Its cache is capped** at 0.25 GB (`MONGO_CACHE_GB`), its journal files are 10 MB instead of two preallocated 100 MB files, and its diagnostic data collection is off. A fresh database takes about 11 MB of disk.
- **The image is 221 MB to download** (1.04 GB on disk): Ubuntu 24.04, Node 26 and npm copied from the official Node image, `mongodb-org-server` 8.0 only (not the full `mongodb-org` set), and `mongosh` from npm on the same Node (183 MB, against 290 MB for the packaged one, which bundles its own Node). For comparison, gantry's 326 image is about 190 MB plus the `mongo:7` sidecar image, and the full gantry image is 4.88 GB.
- **No Docker, no compose, no sshd, no compilers.** Coder brings its own agent and SSH. bcrypt installs from its prebuilt binary (checked).
- **Ten VS Code extensions,** and Jest runs only on demand, so it does not run tests in the background.

## What is in the image

| Need | Tools | Where 326 uses it |
| --- | --- | --- |
| Run and test apps | Node 26, npm | Every unit; `npm start`, `npm test` (Jest with `--experimental-vm-modules`) |
| Database | MongoDB 8.0 server, mongosh 2 | Unit 12 on, Sprints 3 to 5 (Mongoose) |
| Version control | git, gh | Labs, team repos, PRs |
| Shell | curl, jq, less, lsof, nano (default `$EDITOR`), vim-tiny, procps, sudo | `curl` in the unit pages, git's editor in Lab 06's rebase |

## The database

```
dc-up mongo        # or: 326-db start
mongo-dev          # mongosh on devdb (or: 326-db shell)
dc-down            # or: 326-db stop
326-db status | logs | restart
```

The connection string is the one the course has used all term, so a team's `.env` from the gantry dev container works unchanged:

```
MONGODB_URI="mongodb://dev:devpassword@mongo:27017/devdb?authSource=admin"
```

How that works: `326-db` adds `mongo` (and `mongodb`) as names for 127.0.0.1 in `/etc/hosts` when the workspace starts. The first start creates the `dev` user (root role, `admin` auth database) and runs `mongo-init.js`, which sets up `devdb.users` with a unique email index, the same as gantry's init script. `mongod` listens only on 127.0.0.1 and requires a password. Data lives in `~/project/.mongodb`, which survives a workspace stop and start; set `MONGO_DIR` to move it. A stale lock left by a hard stop is cleared on the next start.

## VS Code extensions

Coder's browser VS Code is code-server, which installs extensions from [Open VSX](https://open-vsx.org). Each one below was checked on Open VSX on 2026-12-02. Two of gantry's are not there and were dropped or replaced: `otovo-oss.htmx-tags` (replaced by `CraigRBroughton.htmx-attributes`) and the `cktan21.cursor--themes` color theme. The material icon theme was dropped to keep the list short.

| Extension | ID | Why |
| --- | --- | --- |
| ESLint | `dbaeumer.vscode-eslint` | Lint as you type |
| Prettier | `esbenp.prettier-vscode` | Format on save |
| EJS | `DigitalBrainstem.javascript-ejs-support` | EJS views |
| Tailwind CSS | `bradlc.vscode-tailwindcss` | Class completion |
| HTMX | `CraigRBroughton.htmx-attributes` | `hx-*` attribute completion |
| MongoDB | `mongodb.mongodb-vscode` | Browse the workspace database |
| REST Client | `humao.rest-client` | Send requests from `.http` files |
| Jest | `Orta.vscode-jest` | Run and debug tests from the editor, on demand |
| Git Graph | `mhutchie.git-graph` | Branch history |
| Error Lens | `usernamehw.errorlens` | Errors on the line itself |

## Files

```
.devcontainer/
  devcontainer.json   extensions, settings, port 3000, MongoDB switches
  Dockerfile          Ubuntu 24.04, Node 26, MongoDB 8.0, user `coder`
  db.sh               installed as `326-db`: start, stop, shell, logs
  mongo-init.js       first-start database setup (users email index)
  bashrc-326.sh       dc-up, dc-down, mongo-dev and gantry's npm, curl
                      and git aliases
  check-tools.sh      installed as `326-check`
.env.example          the course's PORT and MONGODB_URI
.editorconfig, .gitignore
examples/notes-app/   Express + Mongoose + Jest in the team-project layout
                      (routes, service, repository), to try it all on day one
```

## Try it

In a fresh workspace terminal:

```
326-check
cd ~/project/examples/notes-app
cp .env.example .env
npm install
npm test           # 3 tests pass with MongoDB stopped
dc-up mongo
npm start          # Listening on http://localhost:3000
```

In a second terminal, `POST localhost:3000/api/notes -d '{"text":"hello"}'`, then `GET localhost:3000/api/notes`. Stop and restart the server (or the whole workspace and `dc-up mongo` again), and the note is still there.

## Tested

Built and checked on 2026-12-02 with Docker on x86_64, with a 2 GiB memory limit. `326-check` passes all 12 checks. `examples/notes-app` passes its Jest tests with MongoDB stopped, connects with the course `MONGODB_URI`, saves a note through the API, and still has it after a hard container kill and restart. A wrong password is refused, an unauthenticated read is refused, and `mongod` listens only on 127.0.0.1. `npm install bcrypt` works with no compiler. `MONGO_AUTOSTART=1` starts MongoDB on workspace start. Not yet checked: the browser editor, the extensions and `/etc/hosts` in a real Coder workspace.

## Notes for CSCF

- **Point Envbuilder at this folder.** The dev container is `variants/326-coder/.devcontainer/` in `timdrichards/gantry` (public). If you prefer a repository with `.devcontainer/` at the root, as for 198C, this folder can be copied to its own repository unchanged.
- **One container is enough.** MongoDB is inside the image, so the pod needs no sidecar, no Docker socket and no privileged mode.
- **`/etc/hosts`.** `326-db` adds `127.0.0.1 mongo mongodb` with passwordless sudo when the workspace starts. If your pods make `/etc/hosts` read-only or drop sudo, adding a `hostAliases` entry for `mongo` and `mongodb` to 127.0.0.1 in the pod spec does the same thing. `326-check` shows it on the `db-host` line.
- **Memory.** 2 GiB is plenty: about 310 MB with MongoDB and an app running, leaving room for code-server and `npm install`.
- **Web preview.** Apps listen on port 3000 (`process.env.PORT || 3000`), the same as the Node Web Preview in the sample workspace.
- **User and folder.** The image runs as `coder` (uid 1000) with the project in `/home/coder/project`, matching the pilot workspaces. MongoDB's data goes in `~/project/.mongodb` so it lives on the persistent volume.
- **Starter files.** Students clone their team repository under `~/project`. Nothing course-private is in this folder.

## Build it locally

```bash
docker build -t 326-coder:dev variants/326-coder/.devcontainer
docker run --rm -it --memory=2g 326-coder:dev bash -ic 326-check
```
