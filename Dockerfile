FROM node:26-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run build

# The platform base image already carries Alpine's security fixes.
FROM ghcr.io/cujarrett/base-nginx:1.31-alpine@sha256:e5fceb86de27f215b4ab986b168e7d1602a055e6f54c3b8f65131947638fb56c
COPY --from=build /app/dist/js-pollock/browser /usr/share/nginx/html
EXPOSE 80
