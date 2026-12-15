FROM node:26-alpine@sha256:6bd9ab43c0ec0190ca7b2d193906cb8b7edf6e7f4afa43ddeccd6452710bffb5 AS build
WORKDIR /app
COPY package*.json .npmrc ./
RUN npm ci
COPY . .
RUN npm run build

# The platform base image already carries Alpine's security fixes.
FROM ghcr.io/cujarrett/base-nginx:1.31-alpine@sha256:ac2594b8eaf2bf59ac0e0754d08ca056ee66f8afa744e1b9360887748ee3d589
COPY --from=build /app/dist/js-pollock/browser /usr/share/nginx/html
EXPOSE 80
