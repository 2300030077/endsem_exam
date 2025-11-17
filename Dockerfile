# Stage 1 — build the Vite app
FROM node:18-alpine AS builder
WORKDIR /app
# copy lock and package first for better caching
COPY package*.json ./
RUN npm ci
COPY . .
# build outputs to "dist" by default for Vite
RUN npm run build

# Stage 2 — serve with nginx
FROM nginx:stable-alpine
# Remove default nginx html
RUN rm -rf /usr/share/nginx/html/*
# Copy built files from builder
COPY --from=builder /app/dist /usr/share/nginx/html

# Optional: custom nginx conf for SPA routing
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
