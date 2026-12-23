FROM node:26-alpine@sha256:6bd9ab43c0ec0190ca7b2d193906cb8b7edf6e7f4afa43ddeccd6452710bffb5 AS build
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run build

# The platform base image already carries Alpine's security fixes.
FROM ghcr.io/cujarrett/base-nginx:1.31-alpine@sha256:1fa7cbd5a4242c3075764af0c5e6bc13a494a70845d8a873b7569a5df25bd7fe
COPY --from=build /app/dist/js-pollock/browser /usr/share/nginx/html
EXPOSE 80
