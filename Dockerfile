# syntax=docker/dockerfile:1
FROM python:3.15-slim AS finder-base
WORKDIR /app

RUN apt-get update && apt-get install -y build-essential curl make supervisor \
    && curl -fsSL https://deb.nodesource.com/setup_26.x | bash - \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

FROM finder-base
WORKDIR /app

EXPOSE 80

COPY --from=ghcr.io/techarohq/anubis:latest /ko-app/anubis /ko-app/anubis
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY botPolicy.yaml /data/cfg/botPolicy.yaml

COPY . .
RUN echo "# Set your secrets manually using environment variables" > Makefile.secret

RUN --mount=type=cache,target=/root/.cache/pip \
    python -m venv env && \
    ./env/bin/pip install uv

RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=cache,target=/root/.npm \
    make docker-deps build USE_UV=1 SHELL=bash

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]