From nginx:alpine
Run rm -rf / usr/share/nginx/html/
copy . /usr/share/nginx/html/
WORKDIR /app
EXPOSE 80
cmd ["nginx", "-g", "deamon off;"]

