#! /bin/bash
# Programming and idea by : Iman Homayouni
# GitLab : https://gitlab.homayouni.info/
# Email : iman@homayouni.info
# Last update : Tue, 09 Sep 2025 11:20:29
# docker-mailserver-roundcubemail v1.0.1 [main branch]
# ------------------------------------------------------------------------------------------------------------- #
# Just run in focal|jammy|noble distribution [Linux Ubuntu 20.04|22.04|24.04]
# ------------------------------------------------------------------------------------------------------------- #

# create home variable
home=$(pwd)

# change dir to temp
cd /tmp/

# download check-root-privilege project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/check-root-privilege -b main

# run check-root-privilege script
bash check-root-privilege/check-root-privilege.sh &> /dev/null
[ "$?" != "0" ] && echo 'Permission denied. use root user' && exit 1

# download find-os-version project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/find-os-version -b main

# run find-os-version script
bash find-os-version/find-os-version.sh | grep -i 'focal\|jammy\|noble' &> /dev/null
[ "$?" != "0" ] && echo 'Only focal|jammy|noble distribution [Linux Ubuntu 20.04|22.04|24.04] supported' && exit 1

# download docker-installer project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/docker-installer -b main

# run docker-installer script
cd docker-installer ; bash docker-installer.sh

# back to origin directory
cd "$home"

# update apt headers
apt-get update

# install some packages in system
apt-get install -y net-tools

# remove .git directory
rm -rf .git

# print msg in terminal
echo -e  "[>] ----------------------------------------------------------------------------------------------------- [<]"
echo -e  "[>] \e[93mDefault mail server A record is : mail.homayouni.info \e[0m"
echo -en "[>] Enter your domain : " ; read domain
echo -e  "[>] ----------------------------------------------------------------------------------------------------- [<]"
echo -en "[>] Press enter to continue " ; read null

# check domain variable
[ -z $domain ] && domain='mail.homayouni.info'

# change domain in compose file
sed -i "s/mail.homayouni.info/$domain/g" docker-compose.yml

# run compose file
docker compose -f docker-compose.yml up -d

# find dns name
dns=$(echo "$domain" | rev | cut -d '.' -f 1,2 | rev)

# create user
docker exec -it mailserver bash -c "setup email add admin@$dns 123456"

# change directory
cd /opt/

# clone nginx-rp project
git clone https://gitlab.homayouni.info/homayouni/nginx-rp -b main

# remove dir
rm -rf /opt/nginx-rp/conf.d/ &> /dev/null

# create config directory
mkdir /opt/nginx-rp/conf.d &> /dev/null

# create nginx config file
cat << EOF > /opt/nginx-rp/conf.d/$domain.conf
server {
    listen       80;
    server_name  $domain;
    return 301 https://\$host\$request_uri;
}
server {
        listen 443 ssl;
        server_name $domain;
        ssl_certificate /etc/nginx/certs/PublicKey.crt;
        ssl_certificate_key /etc/nginx/certs/PrivateKey.key;
        ssl_session_timeout 15m;
        ssl_protocols SSLv2 SSLv3 TLSv1 TLSv1.1 TLSv1.2;
        ssl_ciphers HIGH:!aNULL:!MD5;
        ssl_prefer_server_ciphers   on;

        location / {
                client_max_body_size 10240m;
                proxy_pass http://127.0.0.1:8080;
                proxy_http_version 1.1;
                proxy_set_header Upgrade \$http_upgrade;
                proxy_set_header Connection 'upgrade';
                proxy_set_header Host \$host;
                proxy_cache_bypass \$http_upgrade;
        }
}
EOF

# change directory
cd /opt/nginx-rp

# run nginx-rp program
bash nginx-rp.sh down ; bash nginx-rp.sh up

# wait 5 seconds
sleep 5

# clean up terminal
clear

# print msg in terminal
echo -e "[>] ------------------------------------------------------------------------------------------ [<]"
echo -e "[>] \e[92mDefault email is : admin@$dns [password:123456] \e[0m"
echo -e "[>] \e[92mYou can create another email using : \e[0m"
echo -e "[>] \e[92mdocker exec -it mailserver bash -c 'setup email add test@$dns pass123' \e[0m"
echo -e "[>] ------------------------------------------------------------------------------------------ [<]"
