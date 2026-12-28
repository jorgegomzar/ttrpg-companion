FROM oven/bun:1 AS builder

WORKDIR /app

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

COPY . .

RUN bun run build

FROM nginx:alpine-slim AS runner

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80
LABEL "traefik.http.middlewares.web-app-auth.basicauth.users=${BASIC_AUTH_USERS}"

CMD ["nginx", "-g", "daemon off;"]
