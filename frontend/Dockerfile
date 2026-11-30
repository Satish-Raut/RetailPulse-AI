
# STAGE 1: BUILD STAGE
# ==========================================

FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY . .

ARG VITE_API_BASE_URL=http://localhost:8081

# Make the build argument available as an environment variable.
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL

# Generates optimized static files inside /app/dist.
RUN npm run build


# STAGE 2: PRODUCTION STAGE
# ==========================================

FROM nginx:alpine

RUN apk upgrade --no-cache

# Copy the production build output from Stage 1.
# /app/dist contains the generated HTML, CSS and JavaScript files.
# Nginx serves these files from /usr/share/nginx/html.
COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
