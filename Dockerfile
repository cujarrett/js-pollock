FROM node:26-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run build

# The platform base image already carries Alpine's security fixes.
FROM ghcr.io/cujarrett/base-nginx:1.31-alpine@sha256:d08965f1632e386430eb32a87e3a60f05bcc468003a034158b93189c4fa5f4df
COPY --from=build /app/dist/js-pollock/browser /usr/share/nginx/html
EXPOSE 80
