FROM node:26-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS build
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run build

# The platform base image already carries Alpine's security fixes.
FROM ghcr.io/cujarrett/base-nginx:1.31-alpine@sha256:563dfaa703575ce4b618270faed56751d25d38ce381e3287fd06dd1abdc4d3d0
COPY --from=build /app/dist/js-pollock/browser /usr/share/nginx/html
EXPOSE 80
