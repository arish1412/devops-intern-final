FROM nginx:1.27-alpine

ARG BUILD_SHA=local

COPY nginx.conf /etc/nginx/nginx.conf
COPY index.html /tmp/index.html

RUN addgroup -S nginx-app \
    && adduser -S -G nginx-app -H nginx-app \
    && sed "s|@@BUILD_SHA@@|${BUILD_SHA}|g" /tmp/index.html > /usr/share/nginx/html/index.html \
    && rm /tmp/index.html \
    && mkdir -p /tmp/nginx/client_body_temp /tmp/nginx/proxy_temp /tmp/nginx/fastcgi_temp /tmp/nginx/uwsgi_temp /tmp/nginx/scgi_temp \
    && chown -R nginx-app:nginx-app /usr/share/nginx/html /var/cache/nginx /tmp/nginx

USER nginx-app

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1

ENTRYPOINT ["nginx"]
CMD ["-g", "daemon off;"]
