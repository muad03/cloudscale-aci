# Small official web server image
FROM nginx:alpine

# Put our page in the folder that nginx serves
COPY index.html /usr/share/nginx/html/index.html

# Documents the port nginx listens on
EXPOSE 80
