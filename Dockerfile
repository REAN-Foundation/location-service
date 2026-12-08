# Pod image for location-service (deploy-as-pod branch). The Lambda on develop does not use this file.
FROM node:18-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY tsconfig.json location.config.json location.config.local.json ./
COPY src ./src
RUN npm run build

FROM node:18-alpine
# aws-cli: used by entrypoint.sh when a config file is kept in S3, as in the other services
RUN apk add --no-cache bash dos2unix aws-cli
RUN npm install -g pm2@5
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY --from=builder /app/dist/ ./
COPY entrypoint.sh ./
RUN dos2unix /app/entrypoint.sh && chmod +x /app/entrypoint.sh
EXPOSE 3000
ENTRYPOINT ["/bin/bash", "-c", "/app/entrypoint.sh"]
