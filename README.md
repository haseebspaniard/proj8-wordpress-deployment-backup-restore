# 🚀 Project 8: WordPress Deployment, Backup & Restoration on Ubuntu

A complete real-world DevOps project covering WordPress deployment on a LEMP stack (Linux, Nginx, MySQL, PHP), full backup automation, complete removal, and restoration from backup — all done via the Linux terminal.

---

## 📋 Table of Contents
- [Project Objective](#project-objective)
- [Tech Stack](#tech-stack)
- [Prerequisites & System Check](#prerequisites--system-check)
- [Project Structure](#project-structure)
- [Step 1: WordPress Installation](#step-1-wordpress-installation)
- [Step 2: Backup](#step-2-backup)
- [Step 3: Complete Removal](#step-3-complete-removal)
- [Step 4: Restoration](#step-4-restoration)
- [Screenshots](#screenshots)
- [Key Learnings](#key-learnings)
- [Author](#author)

---

## 🎯 Project Objective

1. Deploy a WordPress website on Ubuntu with Nginx, MySQL, and PHP
2. Perform a complete automated backup (files + database + config)
3. Completely remove WordPress and all its dependencies
4. Restore the website from backup and verify full recovery

---

## 🛠️ Tech Stack

| Component | Version |
|-----------|---------|
| OS | Ubuntu (VirtualBox) |
| Web Server | Nginx |
| Database | MySQL 8.4.8 |
| PHP | PHP 8.5.4-FPM |
| WordPress | Latest |
| Theme | Astra |
| CLI Tool | WP-CLI 2.12.0 |

---

## ⚙️ Prerequisites & System Check

Before starting, always check what is already installed on your system. Previous projects may leave behind conflicting configurations.

```bash
# Check web servers
apache2 -v 2>/dev/null && echo "Apache INSTALLED" || echo "Apache NOT installed"
nginx -v 2>/dev/null && echo "Nginx INSTALLED" || echo "Nginx NOT installed"

# Check what's running on ports 80 and 443
sudo ss -tlnp | grep -E ':80|:443'

# Check running services
sudo systemctl list-units --type=service --state=running | grep -E 'apache|nginx|mysql|mariadb|php'

# Check PHP
php -v 2>/dev/null || echo "PHP NOT installed"

# Check MySQL
mysql --version 2>/dev/null || echo "MySQL NOT installed"

# Check existing web files
ls /var/www/html/

# Check existing databases
sudo mysql -e "SHOW DATABASES;"

# Check disk space
df -h /

# Check existing WordPress
find /var/www -name "wp-config.php" 2>/dev/null && echo "WordPress found" || echo "No WordPress found"

# Check Nginx configs
ls /etc/nginx/sites-enabled/
ls /etc/nginx/sites-available/
```

### 🧹 Cleanup Before Starting

If you have previous WordPress installations, clean them up first:

```bash
# Remove old WordPress files
sudo rm -rf /var/www/html/wordpress

# Drop old database
sudo mysql -e "DROP DATABASE IF EXISTS wordpress_db;"
sudo mysql -e "DROP USER IF EXISTS 'wordpress_user'@'localhost';"
sudo mysql -e "FLUSH PRIVILEGES;"

# Remove old Nginx WordPress config
sudo rm -f /etc/nginx/sites-enabled/wordpress
sudo rm -f /etc/nginx/sites-available/wordpress
sudo nginx -t && sudo systemctl reload nginx
```

---

## 📁 Project Structure
```
wp-project/
├── scripts/
│   ├── backup.sh        # Automated backup script
│   └── restore.sh       # Automated restore script
├── backups/             # Backup files stored here
│   ├── wp-files-<timestamp>.tar.gz
│   ├── wp-db-<timestamp>.sql.gz
│   └── nginx-wordpress-<timestamp>.conf
├── screenshots/         # Project screenshots
└── README.md
```
---

## 🔧 Step 1: WordPress Installation

### 1.1 Create Database and User

```bash
sudo mysql -e "CREATE DATABASE wordpress_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
sudo mysql -e "CREATE USER 'wordpress_user'@'localhost' IDENTIFIED BY 'StrongPass@123';"
sudo mysql -e "GRANT ALL PRIVILEGES ON wordpress_db.* TO 'wordpress_user'@'localhost';"
sudo mysql -e "FLUSH PRIVILEGES;"

# Verify
sudo mysql -e "SHOW DATABASES;"
sudo mysql -e "SELECT User, Host FROM mysql.user WHERE User='wordpress_user';"
```

### 1.2 Download and Install WordPress

```bash
cd /tmp
wget -4 https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz
sudo mv wordpress /var/www/html/wordpress

# Set correct ownership and permissions
sudo chown -R www-data:www-data /var/www/html/wordpress
sudo chmod -R 755 /var/www/html/wordpress
```

### 1.3 Configure wp-config.php

```bash
sudo cp /var/www/html/wordpress/wp-config-sample.php /var/www/html/wordpress/wp-config.php

sudo sed -i "s/database_name_here/wordpress_db/" /var/www/html/wordpress/wp-config.php
sudo sed -i "s/username_here/wordpress_user/" /var/www/html/wordpress/wp-config.php
sudo sed -i "s/password_here/StrongPass@123/" /var/www/html/wordpress/wp-config.php

# Verify
grep -E "DB_NAME|DB_USER|DB_PASSWORD" /var/www/html/wordpress/wp-config.php
```

### 1.4 Configure Nginx

```bash
sudo nano /etc/nginx/sites-available/wordpress
```

Paste the following config:

```nginx
server {
    listen 80;
    server_name localhost;
    root /var/www/html/wordpress;
    index index.php index.html index.htm;

    location / {
        try_files $uri $uri/ /index.php?$args;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.5-fpm.sock;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.ht {
        deny all;
    }
}
```

```bash
# Enable and reload
sudo ln -s /etc/nginx/sites-available/wordpress /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
```

### 1.5 Install WP-CLI

```bash
cd /tmp
wget -4 https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
chmod +x wp-cli.phar
sudo mv wp-cli.phar /usr/local/bin/wp
wp --info
```

### 1.6 Install Theme and Configure Homepage

```bash
cd /var/www/html/wordpress

# Install and activate Astra theme
sudo -u www-data wp theme install astra --activate --path=/var/www/html/wordpress

# Create homepage
sudo -u www-data wp post create \
  --post_type=page \
  --post_title='Home' \
  --post_content='<!-- wp:heading {"level":1} --><h1>Abdul Haseeb | Cloud &amp; DevOps Engineer</h1><!-- /wp:heading --><!-- wp:paragraph --><p>Welcome to my Cloud &amp; DevOps learning journey. Currently building real-world skills in Linux, Nginx, MySQL, WordPress deployment, backup &amp; restoration.</p><!-- /wp:paragraph -->' \
  --post_status=publish \
  --path=/var/www/html/wordpress

# Get page ID
sudo -u www-data wp post list --post_type=page --path=/var/www/html/wordpress

# Set as static homepage (replace 6 with your actual page ID)
sudo -u www-data wp option update show_on_front page --path=/var/www/html/wordpress
sudo -u www-data wp option update page_on_front 6 --path=/var/www/html/wordpress
```

---

## 💾 Step 2: Backup

The backup script automates backing up WordPress files, database, and Nginx config in one command.

### backup.sh

```bash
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

echo "[1/3] Backing up WordPress files..."
sudo tar -czf $BACKUP_DIR/wp-files-$TIMESTAMP.tar.gz $WP_DIR
echo "      Done: wp-files-$TIMESTAMP.tar.gz"

echo "[2/3] Backing up database..."
mysqldump --no-tablespaces -u$DB_USER -p$DB_PASS $DB_NAME | gzip > $BACKUP_DIR/wp-db-$TIMESTAMP.sql.gz
echo "      Done: wp-db-$TIMESTAMP.sql.gz"

echo "[3/3] Backing up Nginx config..."
sudo cp /etc/nginx/sites-available/wordpress $BACKUP_DIR/nginx-wordpress-$TIMESTAMP.conf
echo "      Done: nginx-wordpress-$TIMESTAMP.conf"

echo "========================================="
echo " Backup Complete!"
echo " Location: $BACKUP_DIR"
ls -lh $BACKUP_DIR
echo "========================================="
```

```bash
# Run backup
chmod +x ~/wp-project/scripts/backup.sh
~/wp-project/scripts/backup.sh
```

---

## 🗑️ Step 3: Complete Removal

```bash
# Remove WordPress files
sudo rm -rf /var/www/html/wordpress

# Drop database and user
sudo mysql -e "DROP DATABASE wordpress_db;"
sudo mysql -e "DROP USER 'wordpress_user'@'localhost';"
sudo mysql -e "FLUSH PRIVILEGES;"

# Remove Nginx config
sudo rm /etc/nginx/sites-enabled/wordpress
sudo rm /etc/nginx/sites-available/wordpress
sudo nginx -t && sudo systemctl reload nginx

# Verify everything is gone
echo "=== WEB FILES ===" && ls /var/www/html/
echo "=== DATABASES ===" && sudo mysql -e "SHOW DATABASES;"
echo "=== NGINX SITES ===" && ls /etc/nginx/sites-enabled/
echo "=== WORDPRESS ===" && find /var/www -name "wp-config.php" 2>/dev/null || echo "No WordPress found"
```

---

## ♻️ Step 4: Restoration

### restore.sh

```bash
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

echo "[1/5] Recreating database and user..."
sudo mysql -e "CREATE DATABASE IF NOT EXISTS $DB_NAME DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
sudo mysql -e "CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';"
sudo mysql -e "GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';"
sudo mysql -e "FLUSH PRIVILEGES;"
echo "      Done."

echo "[2/5] Restoring WordPress files..."
sudo tar -xzf $BACKUP_DIR/wp-files-*.tar.gz -C /
echo "      Done."

echo "[3/5] Setting permissions..."
sudo chown -R www-data:www-data $WP_DIR
sudo chmod -R 755 $WP_DIR
echo "      Done."

echo "[4/5] Restoring database..."
zcat $BACKUP_DIR/wp-db-*.sql.gz | sudo mysql -u$DB_USER -p$DB_PASS $DB_NAME
echo "      Done."

echo "[5/5] Restoring Nginx config..."
sudo cp $BACKUP_DIR/nginx-wordpress-*.conf /etc/nginx/sites-available/wordpress
sudo ln -sf /etc/nginx/sites-available/wordpress /etc/nginx/sites-enabled/wordpress
sudo nginx -t && sudo systemctl reload nginx
echo "      Done."

echo "========================================="
echo " Restore Complete! Visit http://localhost"
echo "========================================="
```

```bash
# Run restore
chmod +x ~/wp-project/scripts/restore.sh
~/wp-project/scripts/restore.sh
```

---

## 📸 Screenshots

### Screenshot 1 — WordPress Live
![WordPress Live](screenshots/screenshot-1-wordpress-live.png)

### Screenshot 2 — Backup Created
![Backup Created](screenshots/screenshot-2-backup-created.png)

### Screenshot 3 — WordPress Removed
![WordPress Removed](screenshots/screenshot-3-wordpress-removed.png)

### Screenshot 4 — WordPress Restored
![WordPress Restored](screenshots/screenshot-4-wordpress-restored.png)

---

## 💡 Key Learnings

- Always check existing system state before starting any deployment
- Use UUIDs and proper user privileges for database security
- `--no-tablespaces` flag needed for mysqldump with MySQL 8+ restricted users
- `tar: Removing leading /` warning is harmless — relative paths are safer for portability
- Always run `sudo nginx -t` before reloading Nginx — never reload a broken config
- Use `www-data` user when running WP-CLI commands to match Nginx file ownership
- `ln -sf` during restore uses force flag to overwrite existing symlinks safely
- Backup files + database + config — all three are needed for full recovery
- Never store passwords in scripts for production — use environment variables or secret managers

---

## 👤 Author
**Abdul Haseeb**
Cloud & DevOps Learner | Former CS Teacher (3.5 years)

[![Medium](https://img.shields.io/badge/Medium-black?style=flat&logo=medium)](https://medium.com/@haseebabdul480)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-blue?style=flat&logo=linkedin)](https://www.linkedin.com/in/abdulhaseebas)
[![GitHub](https://img.shields.io/badge/GitHub-grey?style=flat&logo=github)](https://github.com/haseebspaniard)
