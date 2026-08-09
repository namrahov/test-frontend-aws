# test-frontend -> ECR -> EKS  (bax: ../deploy-eks)
#
# Qurmaq:
#   cd ../deploy-eks && terraform output -raw ecr_login   # cixan emri islet
#   docker build --platform linux/amd64 -t <ECR_FRONTEND_URL>:v1.0.0 .
#   docker push <ECR_FRONTEND_URL>:v1.0.0
#
# <ECR_FRONTEND_URL>:  cd ../deploy-eks && terraform output -raw ecr_frontend_url
#
# --platform VACIBDIR: EKS Auto Mode default olaraq x86_64 node qaldirir.

# ---------- 1) Build ----------
FROM node:22-alpine AS build
WORKDIR /app

# Evvel yalniz manifest fayllari -> npm layer-i cache olunur.
COPY package.json package-lock.json ./

# `npm ci` (install deyil): package-lock.json-a hərfi əməl edir,
# ona gore build reproduksiya olunandir.
RUN npm ci

COPY . .

# Vite `dist/` qovlugu yaradir - orada yalniz statik fayllar var.
# QEYD: vite.config.js-deki `server.proxy` YALNIZ dev-server ucundur,
# bu build-a dusmur. Prod-da /api-ni ALB Ingress backend-e yonlendirir
# (../deploy-eks/04-ingress.yaml), ona gore browser eyni origin gorur
# ve CORS lazim olmur.
RUN npm run build

# ---------- 2) Runtime ----------
# nginx-unprivileged: 8080 portunda dinleyir, UID 101 altinda islyir,
# pid faylini /tmp-e yazir. Adi `nginx` image-i root teleb edir ve
# 03-frontend.yaml-daki runAsNonRoot ile ISLEMIR
# ("bind() to 0.0.0.0:80 failed (13: Permission denied)").
FROM nginxinc/nginx-unprivileged:1.27-alpine AS runtime

# Image-in oz default.conf-u da 8080-de dinleyir, amma SPA fallback-i yoxdur.
# k8s-de bu qovluq nginx-config ConfigMap-i ile evez olunur
# (03-frontend.yaml -> try_files ... /index.html).
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 8080

# Base image-in oz CMD-si saxlanilir: nginx -g "daemon off;"
