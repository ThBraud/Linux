echo "Debut du programme"
echo "Installation de restic"
apt-get install restic
restic init --repo /mnt/backup/repo 


echo "Installation de rclone"
sudo apt install rclone 

echo "Installation de curl"
sudo apt-get install curl

echo "Installation de Crontab"
sudo apt update && sudo apt install cron  
sudo systemctl enable cron 

echo "Création d'un fichier backup qui sauvegarde dans le repo"
cd /usr/local/bin 
touch /usr/local/bin/backup.sh 
echo "sudo restic -r /mnt/backup/repo --verbose backup /etc/systemd/system/gotosocial.service " > backup2.sh 
sudo chmod +x ./backup.sh 

echo "Automatisation des sauvegardes toutes les heures"
crontab -e 
0 */1 * * * /usr/local/bin/backup.sh 
echo "Control + x puis y et ENTRER pour quitter ce menu"
sleep 10

echo "Créer et configurer un rclone (a configurer seul)"
rclone config
N
Googledrive
22
sleep 20

echo "cliquer sur le lien et suivre les instructions"
sleep 20
q

echo "copier les données vers le serveur distant"
rclone copy --progress /mnt/backup googledrive:backup


