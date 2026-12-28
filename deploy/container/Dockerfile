# Static reader. Build from the repository root, with Dockerfile.dockerignore.
FROM nginx:stable-alpine@sha256:83cc137be6094da4a311e2882a048eb15d463ff06250f4c05dd611d27468bdce
COPY deploy/container/preview.conf /etc/nginx/nginx.conf
COPY site/ /srv/frontier/
USER 101:101
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD wget -qO /dev/null http://127.0.0.1:8080/data/catalog.json || exit 1
ENTRYPOINT ["nginx"]
CMD ["-g","daemon off;"]
