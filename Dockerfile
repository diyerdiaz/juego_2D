# Sirve la página navideña de Noches de Diciembre y la versión Web del juego.
# La versión Web se baja del último Release de GitHub (los archivos exportados no están en git).
ARG URL_RELEASES=https://github.com/diyerdiaz/juego_2D/releases/latest/download

FROM alpine:3.20 AS juego_web
ARG URL_RELEASES
ADD ${URL_RELEASES}/noches-de-diciembre-web.zip /tmp/web.zip
RUN mkdir /web && unzip -q /tmp/web.zip -d /web && test -f /web/index.html

FROM nginx:1.27-alpine
RUN rm -rf /usr/share/nginx/html/*
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY pagina/ /usr/share/nginx/html/
COPY --from=juego_web /web/ /usr/share/nginx/html/jugar/

EXPOSE 8056

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
	CMD wget -q --spider http://127.0.0.1:8056/ || exit 1
