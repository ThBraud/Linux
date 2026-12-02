echo "lancement du script ..."

echo "installer SQLite et créer une database"
apt-get install -y sqlite3 libsqlite3-dev 
sqlite3 Utilisateur.db 

echo "installer Caddy :"
apt update
apt install -y debian-keyring debian-archive-keyring apt-transport-https curl
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | tee /etc/apt/sources.list.d/caddy-stable.list
apt update
apt install -y caddy 

systemctl enable caddy
systemctl start caddy

echo "installer go :"
wget https://go.dev/dl/go1.24.6.linux-amd64.tar.gz 
tar -C /usr/local -xzf go1.24.6.linux-amd64.tar.gz
export PATH=$PATH:/usr/local/go/bin 
echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc 

echo "installer git"
apt install -y git-all

echo "faire un git clone puis lancer build.sh"
cd /usr/local/go/src
mkdir code.superseriousbusiness.org
cd /usr/local/go/src/code.superseriousbusiness.org
mkdir gotosocial
cd /usr/local/go/src/code.superseriousbusiness.org/gotosocial
git clone https://codeberg.org/superseriousbusiness/gotosocial.git
cd /usr/local/go/src/code.superseriousbusiness.org/gotosocial/gotosocial/scripts
chmod +x build.sh
cd ..
./scripts/build.sh
cd

echo "installation de gotosocial"
mkdir -p /gotosocial/storage/certs 
cd /gotosocial 
GTS_VERSION=0.20.1 #Ici faut modifier la version si besoin
GTS_TARGET=linux_amd64
wget https://codeberg.org/superseriousbusiness/gotosocial/releases/download/v${GTS_VERSION}/gotosocial_${GTS_VERSION}_${GTS_TARGET}.tar.gz

tar -xzf gotosocial_${GTS_VERSION}_${GTS_TARGET}.tar.gz 

#Configuration GoToSocial
echo "configuration"
cd
cd /gotosocial/example 
cp config.yaml /gotosocial 
cd ..
mv config.yaml new_config.yaml 

echo "suivre le tuto et configurer new_config.yaml"
sleep 5
sudoedit /gotosocial/new_config.yaml
./gotosocial --config-path ./new_config.yaml server start > /gotosocial/server.log 2>&1 & #Pour le lancer en arrière plan et qu'il ne coupe pas notre script
#On vérifie qu'il tourne bien
sleep 3
ps aux | grep gotosocial

#Configuration avec Caddy
cd 
cd /etc/caddy 
echo "Voir le rapport pour savoir ce qui faut remplacer dans ce fichier"
sleep 5
sudoedit Caddyfile

#Créer le service pour qu'il démarre automatiquement 
#Création utilisateur et groupe
sudo useradd -r gotosocial
sudo groupadd gotosocial
sudo usermod -a -G gotosocial gotosocial

#Designer comme propriétaire
sudo chown -R gotosocial:gotosocial /gotosocial 

# Copier dans /etc/systemd/system/gotosocial.service.
sudo cp /gotosocial/example/gotosocial.service /etc/systemd/system/ 

#Modifier le fichier 
echo "Voir le rapport pour savoir ce qui faut remplacer dans ce fichier"
sleep 5
sudoedit /etc/systemd/system/gotosocial.service 

#Lancement du service 
sudo systemctl enable --now gotosocial.service 

echo "Redémarrage du serveur dans 5 secondes..."
sleep 5
systemctl reboot