# COMPSCI 326: Web Programming
# Student workspace image for CICS Coder (coder.cs.umass.edu).
#
# One container, no sidecars. Coder builds dev containers with Envbuilder,
# which runs a single container in a Kubernetes pod: there is no Docker
# socket and no docker compose, so gantry's `dc-up mongo` sidecar cannot
# run there. MongoDB is installed in this image instead and started on
# demand by `326-db start` (also `dc-up mongo`, the command students know).
#
# Only what 326 uses: Node and npm (copied from the official Node image, the
# same Node gantry-326 ships), git, gh and curl (all over the unit pages), a
# terminal editor for git, the small tools the shell aliases use, mongod and
# mongosh. No compilers: bcrypt installs from its prebuilt binary.

ARG NODE_VERSION=26
ARG UBUNTU=24.04
FROM node:${NODE_VERSION}-bookworm-slim AS node

FROM ubuntu:${UBUNTU}

ARG USERNAME=coder
ARG USER_UID=1000
ARG USER_GID=1000
ARG MONGO=8.0

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# Base tools, the GitHub CLI and the MongoDB server, in one layer. Only
# mongodb-org-server: not the mongodb-org metapackage, which adds mongos and
# the database tools. libatomic1 is the one library Node needs that the
# Ubuntu base image lacks.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
      ca-certificates curl gnupg git less nano vim-tiny jq procps lsof sudo libatomic1; \
    install -m 0755 -d /etc/apt/keyrings; \
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      -o /etc/apt/keyrings/githubcli.gpg; \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli.gpg] https://cli.github.com/packages stable main" \
      > /etc/apt/sources.list.d/github-cli.list; \
    curl -fsSL https://pgp.mongodb.com/server-${MONGO}.asc \
      | gpg --dearmor -o /etc/apt/keyrings/mongodb.gpg; \
    . /etc/os-release; \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/mongodb.gpg] https://repo.mongodb.org/apt/ubuntu ${VERSION_CODENAME}/mongodb-org/${MONGO} multiverse" \
      > /etc/apt/sources.list.d/mongodb-org.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends gh mongodb-org-server; \
    apt-get purge -y gnupg; apt-get autoremove -y; \
    apt-get clean; rm -rf /var/lib/apt/lists/* /tmp/*

# Node and npm from the official image (glibc build, works on Ubuntu 24.04).
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx \
    && npm config --global set update-notifier false \
    && npm config --global set fund false

# mongosh from npm runs on the Node above: 183 MB, against 290 MB for the
# mongodb-mongosh package, which bundles a second copy of Node.
ARG MONGOSH=2
RUN npm install -g --omit=dev mongosh@${MONGOSH} && npm cache clean --force \
    && rm -rf /root/.npm /tmp/*

# Coder workspaces run as `coder` with the project in /home/coder/project.
# The base image already has an `ubuntu` user at uid 1000; replace it.
# Passwordless sudo lets 326-db add the `mongo` hostname to /etc/hosts.
RUN if id ubuntu >/dev/null 2>&1; then userdel -r ubuntu; fi \
    && groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash ${USERNAME} \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

COPY bashrc-326.sh /etc/profile.d/326.sh
RUN echo '. /etc/profile.d/326.sh' >> /etc/bash.bashrc
COPY mongo-init.js /usr/local/share/326/mongo-init.js
COPY db.sh /usr/local/bin/326-db
COPY check-tools.sh /usr/local/bin/326-check
RUN chmod 0755 /usr/local/bin/326-db /usr/local/bin/326-check

ENV EDITOR=nano \
    NODE_ENV=development
USER ${USERNAME}
WORKDIR /home/${USERNAME}/project
