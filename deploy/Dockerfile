# syntax=docker/dockerfile:1
#
# Light half of the production image: site configuration on top of the base
# image from Dockerfile.base. Rebuilds in seconds (`bash deploy/build.sh final`).

ARG BASE_IMAGE=smk-canvas-base:latest
FROM ${BASE_IMAGE}

COPY --chown=docker:docker config/*.yml /usr/src/app/config/
COPY --chown=docker:docker config/production-local.rb /usr/src/app/config/environments/production-local.rb
COPY --chown=docker:docker theme/ /usr/src/app/public/custom/
COPY --chown=docker:docker nginx/http.conf /usr/src/nginx/conf.d/canvas.conf
COPY --chown=docker:docker nginx/server.conf.erb /usr/src/nginx/server.d/canvas.conf.erb
