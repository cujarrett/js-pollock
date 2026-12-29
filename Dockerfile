FROM node:26-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run build

# The platform base image already carries Alpine's security fixes.
FROM ghcr.io/cujarrett/base-nginx:1.31-alpine@sha256:c9d825e75161819c8cfedc82b1c8c6d466ff418d704b7c178251fb67025ff984
COPY --from=build /app/dist/js-pollock/browser /usr/share/nginx/html
EXPOSE 80
