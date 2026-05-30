#!/bin/bash

# ============================================
# WordPress Full Backup Script
# Author: Abdul Haseeb
# GitHub: https://github.com/haseebspaniard
# ============================================

TIMESTAMP=$(date +%F_%H-%M-%S)
BACKUP_DIR=~/wp-project/backups
WP_DIR=/var/www/html/wordpress
DB_NAME=wordpress_db
DB_USER=wordpress_user
DB_PASS=StrongPass@123

echo "========================================="
echo " WordPress Backup Started — $TIMESTAMP"
echo "========================================="

# 1. Backup WordPress files
echo "[1/3] Backing up WordPress files..."
sudo tar -czf $BACKUP_DIR/wp-files-$TIMESTAMP.tar.gz $WP_DIR
echo "      Done: wp-files-$TIMESTAMP.tar.gz"

# 2. Backup database
echo "[2/3] Backing up database..."
mysqldump --no-tablespaces -u$DB_USER -p$DB_PASS $DB_NAME | gzip > $BACKUP_DIR/wp-db-$TIMESTAMP.sql.gz
echo "      Done: wp-db-$TIMESTAMP.sql.gz"

# 3. Backup Nginx config
echo "[3/3] Backing up Nginx config..."
sudo cp /etc/nginx/sites-available/wordpress $BACKUP_DIR/nginx-wordpress-$TIMESTAMP.conf
echo "      Done: nginx-wordpress-$TIMESTAMP.conf"

echo "========================================="
echo " Backup Complete!"
echo " Location: $BACKUP_DIR"
ls -lh $BACKUP_DIR
echo "========================================="
