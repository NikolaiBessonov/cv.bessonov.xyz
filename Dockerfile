# Pin to an immutable digest; bump deliberately (Renovate/Dependabot can track nginx:alpine)
FROM nginx:alpine@sha256:7fc0fb4af7bf006aeb31aea88069976060f8f0a0a86b667126742cc17f4e31ae

# Pull in Alpine security patches released after this image tag was built
RUN apk update && apk upgrade --no-cache

# Serve on an unprivileged port and hand ownership of nginx's writable paths
# to the built-in non-root "nginx" user so the process can drop root
RUN sed -i 's/listen\s\+80;/listen 8080;/' /etc/nginx/conf.d/default.conf \
    && sed -i '/^user /d' /etc/nginx/nginx.conf \
    && chown -R nginx:nginx /var/cache/nginx /var/log/nginx /run /etc/nginx/conf.d

COPY --chown=nginx:nginx --chmod=0444 index.html styles.css script.js favicon.svg robots.txt sitemap.xml /usr/share/nginx/html/
COPY --chown=nginx:nginx --chmod=0444 icons/ /usr/share/nginx/html/icons/

USER nginx
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
    CMD wget -qO- http://127.0.0.1:8080/ || exit 1
