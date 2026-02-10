FROM nginx:1.28.2-alpine3.23
WORKDIR /usr/share/nginx/html/
COPY index.html ./
EXPOSE 80
