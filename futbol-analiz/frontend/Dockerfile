# Çift Modelli Futbol Analiz — web arayüzü
# 1) node: Next.js statik dışa aktarım (out/)  2) nginx: out/ servis edilir.
#
#   docker build --build-arg NEXT_PUBLIC_API_BASE=http://sunucu:8000 -t futbol-analiz-web .
#   docker run -p 3000:80 futbol-analiz-web
#
# Anlık görüntü (sunucusuz) modu için `export-snapshot` çıktısını kapsayıcıya bağlayın:
#   docker run -p 3000:80 -v /yol/snapshot:/usr/share/nginx/html/snapshot:ro futbol-analiz-web
# (İmajın kendisi hiçbir veri dosyası içermez.)

FROM node:22-alpine AS build
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
# Boş bırakılırsa arayüz API'yi aynı kökende (/api/...) arar; kullanıcı Ayarlar'dan değiştirebilir.
ARG NEXT_PUBLIC_API_BASE=""
ENV NEXT_PUBLIC_API_BASE=${NEXT_PUBLIC_API_BASE}
RUN npm run build && test -f out/index.html && test ! -e out/snapshot

FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/out /usr/share/nginx/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1
