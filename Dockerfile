# Dockerfile para gestion-cobranza-landing-page (React/Vite)

FROM node:24.22.3-alpine AS builder

WORKDIR /app

# Copiar archivos de dependencias
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

# Instalar pnpm
RUN npm install -g pnpm

# Instalar dependencias
RUN pnpm install --frozen-lockfile

# Copiar código fuente
COPY . .

# Variables de entorno para el build (se pasan como build args)
ARG VITE_CONTACT_API_URL=https://chasqui.tisoler.net.ar/v1
ENV VITE_CONTACT_API_URL=$VITE_CONTACT_API_URL

# Construir la aplicación
RUN pnpm run build

# Imagen de producción con Apache
FROM httpd:alpine

# Copiar configuración de Apache para permitir .htaccess (por consistencia con UI)
RUN sed -i \
    -e 's/^#\(LoadModule rewrite_module modules\/mod_rewrite.so\)/\1/' \
    -e 's/AllowOverride None/AllowOverride All/g' \
    /usr/local/apache2/conf/httpd.conf

# Copiar la salida estática generada por Vike
COPY --from=builder /app/dist/client/. /usr/local/apache2/htdocs/

# Exponer puerto (Apache escucha en 80 por defecto)
EXPOSE 80

# Iniciar Apache
CMD ["httpd", "-D", "FOREGROUND"]
