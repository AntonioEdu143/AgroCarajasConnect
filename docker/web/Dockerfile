# syntax=docker/dockerfile:1
FROM debian:bookworm-slim AS build

ARG FLUTTER_VERSION=3.50.3
ENV PATH="/opt/flutter/bin:$PATH" CI=true

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git python3 unzip xz-utils \
    && apt-get clean \
    && find /var/lib/apt/lists -mindepth 1 -delete

RUN git clone --depth 1 --branch "${FLUTTER_VERSION}" \
    https://github.com/flutter/flutter.git /opt/flutter \
    && flutter --no-version-check precache --web

WORKDIR /app
COPY src/agrocarajasconnect/frontend/pubspec.yaml src/agrocarajasconnect/frontend/pubspec.lock ./
RUN flutter --no-version-check pub get --enforce-lockfile

COPY src/agrocarajasconnect/frontend/lib/ lib/
COPY src/agrocarajasconnect/frontend/tool/ tool/
COPY src/agrocarajasconnect/frontend/web/ web/
RUN python3 tool/build_web.py --no-pub

FROM nginx:1.30-alpine
COPY docker/web/default.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web/ /usr/share/nginx/html/
