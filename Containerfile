ARG DEBIAN_VERSION=13.8
ARG HERMES_VERSION=0.23.6


FROM docker.io/gautada/hermes:${HERMES_VERSION}

# ╭――――――――――――――――――╮
# │ METADATA         │
# ╰――――――――――――――――――╯
LABEL org.opencontainers.image.title="devmakhija"
LABEL org.opencontainers.image.description="A specific agent harness: Dev MAkhija - CICD Engineer"
LABEL org.opencontainers.image.url="https://hub.docker.com/r/gautada/devmakhija"
LABEL org.opencontainers.image.source="https://github.com/gautada/devmakhija"
LABEL org.opencontainers.image.license="Liscense"

# ╭――――――――――――――――――╮
# │ PACKAGES         │
# ╰――――――――――――――――――╯
USER root
RUN apt-get update \
 && apt-get upgrade --yes \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# ╭――――――――――――――――――――╮
# │ USER               │
# ╰――――――――――――――――――――╯
# Rename the base user to this container user.
# Follows the same pattern as other gautada containers.
ARG OLDUSER=hermes
ARG USER=dev
RUN /usr/sbin/usermod -l $USER $OLDUSER \
 && /usr/sbin/usermod -d /home/$USER -m $USER \
 && /usr/sbin/groupmod -n $USER $OLDUSER \
 && PASSWORD="$(openssl rand -base64 32 | tr -dc 'A-Za-z0-9' | head -c 24)" \
 && printf '%s:%s\n' "$USER" "$PASSWORD" | /usr/sbin/chpasswd

# ╭――――――――――――――――――――╮
# │ APPLICATION        │
# ╰――――――――――――――――――――╯
WORKDIR /home/${USER}
RUN ln -fsv /mnt/volumes/configuration/_gitconfig .gitconfig \
 && rm /etc/services.d/dashboard/down

# ╭――――――――――――――――――――╮
# │ CONTRACT           │
# ╰――――――――――――――――――――╯
# validate-consumer greps the Containerfile source for these paths.
# The binaries are inherited from the gautada/debian base via symlinks.
# hadolint ignore=DL3059
RUN test -x /usr/bin/container-test && test -x /usr/bin/container-version

# ╭――――――――――――――――――――╮
# │ CONFIG             │
# ╰――――――――――――――――――――╯
ENV HERMES_WRITE_SAFE_ROOT=/home/${USER}/.hermes
WORKDIR /home/${USER}
RUN chown -R ${USER}:${USER} /home/${USER}
# hadolint ignore=DL3002
USER root
