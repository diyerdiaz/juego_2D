# Sirve la página navideña de Noches de Diciembre y la versión Web del juego.
# Antes de construir: ./scripts_dev/exportar.sh (genera builds/).
FROM nginx:1.27-alpine

RUN rm -rf /usr/share/nginx/html/*
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf

COPY pagina/ /usr/share/nginx/html/
COPY builds/web/ /usr/share/nginx/html/jugar/
COPY builds/noches-de-diciembre-android.apk builds/noches-de-diciembre-windows.zip builds/noches-de-diciembre-linux.zip /usr/share/nginx/html/descargas/

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
	CMD wget -q --spider http://127.0.0.1/ || exit 1
