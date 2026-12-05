FROM ghcr.io/cirruslabs/flutter:stable AS flutter_builder

WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
RUN flutter build web --release

FROM node:22-alpine

WORKDIR /app
ENV NODE_ENV=production
ENV PORT=8080

COPY backend ./backend
COPY --from=flutter_builder /app/build/web ./build/web

EXPOSE 8080
CMD ["node", "backend/server.mjs"]
