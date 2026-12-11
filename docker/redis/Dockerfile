FROM redis:7-alpine

RUN apk add --no-cache gettext-envsubst
COPY users.acl.template /usr/local/etc/redis/users.acl.template
