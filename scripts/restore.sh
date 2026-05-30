#!/bin/bash

# ============================================
# WordPress Full Restore Script
# Author: Abdul Haseeb
# GitHub: https://github.com/haseebspaniard
# ============================================

BACKUP_DIR=~/wp-project/backups
WP_DIR=/var/www/html/wordpress
DB_NAME=wordpress_db
DB_USER=wordpress_user
DB_PASS=StrongPass@123

echo "========================================="
echo " WordPress Restore Started"
echo "========================================="

# 1. Recreate database and user
echo "[1/5] Recreating database and user..."
sudo mysql -e "CREATE DATABASE IF NOT EXISTS $DB_NAME DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
sudo mysql -e "CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';"
sudo mysql -e "GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';"
sudo mysql -e "FLUSH PRIVILEGES;"
echo "      Done."

# 2. Restore WordPress files
echo "[2/5] Restoring WordPress files..."
sudo tar -xzf $BACKUP_DIR/wp-files-*.tar.gz -C /
echo "      Done."

# 3. Set correct permissions
echo "[3/5] Setting permissions..."
sudo chown -R www-data:www-data $WP_DIR
sudo chmod -R 755 $WP_DIR
echo "      Done."

# 4. Restore database
echo "[4/5] Restoring database..."
zcat $BACKUP_DIR/wp-db-*.sql.gz | sudo mysql -u$DB_USER -p$DB_PASS $DB_NAME
echo "      Done."

# 5. Restore Nginx config
echo "[5/5] Restoring Nginx config..."
sudo cp $BACKUP_DIR/nginx-wordpress-*.conf /etc/nginx/sites-available/wordpress
sudo ln -sf /etc/nginx/sites-available/wordpress /etc/nginx/sites-enabled/wordpress
sudo nginx -t && sudo systemctl reload nginx
echo "      Done."

echo "========================================="
echo " Restore Complete! Visit http://localhost"
echo "========================================="
