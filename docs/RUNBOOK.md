# Deployment Runbook — Capstone Project Stage 2

## 1. Informasi Server
- **Hostname:** `Hylmi16606`
- **Sistem Operasi:** Ubuntu 26.04.1 LTS (kernel `7.0.0-56-generic` x86_64)
- **User Administrasi:** `hylmi16606` (SSH key Ed25519, autentikasi password nonaktif)
- **IP Host-Only VM:** `192.168.16.66` (akses dari host Windows `192.168.16.1`)
- **Interface NAT (`enp0s3`):** `10.0.2.15`
- **Zona Waktu Server:** UTC

## 2. Layanan Aktif & Lokasi Konfigurasi

| Layanan | Fungsi | File Konfigurasi (Salinan Repo) | Perintah Cek Status |
| :--- | :--- | :--- | :--- |
| **Apache2** | Web server & virtual host (`16606.local`, `admin.16606.local`, `16602.local`) | `web/*.conf` (`/etc/apache2/sites-available/`) | `sudo systemctl status apache2` |
| **BIND9** | DNS server internal (`16606.local`, `www`, `admin`, `mail`, `webmail`, `MX`) | `dns/named.conf.local`, `dns/db.16606`, `dns/db.192` | `sudo systemctl status bind9` |
| **MariaDB 11.8.6** | Database server (`db_16606`, `db_praktikum`, `roundcube`) | `database/50-server.cnf` | `sudo systemctl status mariadb` |
| **vsftpd** | Layanan FTP | `ftp/vsftpd.conf` | `sudo systemctl status vsftpd` |
| **Postfix & Dovecot** | Mail server (SMTP / IMAP) | `mail/main.cf`, `mail/dovecot.conf` | `sudo systemctl status postfix dovecot` |
| **UFW** | Firewall host | `firewall/ufw-rules.txt` | `sudo ufw status verbose` |
| **Fail2ban** | Proteksi brute-force SSH | `firewall/jail.local` | `sudo fail2ban-client status sshd` |
| **OpenSSH** | Remote SSH (key-only) | `ssh/sshd_config` | `sudo sshd -T \| grep -E "passwordauthentication\|pubkeyauthentication"` |

> Catatan: Layanan `nginx` berstatus `inactive`. Kredensial MariaDB untuk backup disimpan di `/root/.my.cnf` (`chmod 600`) dan **tidak** diunggah ke repository ini.

## 3. Verifikasi Keamanan SSH
- Login menggunakan SSH key (PowerShell Windows):
  ```powershell
  ssh hylmi16606@192.168.16.66
  ```
- Uji penolakan password (harus menampilkan `Permission denied (publickey)`):
  ```powershell
  ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password hylmi16606@192.168.16.66
  ```

## 4. Prosedur Backup Otomatis Database (`db_16606`)
- **Skrip backup:** `/usr/local/bin/backup_db.sh` (salinan: `scripts/backup_db.sh`)
- **Direktori backup:** `/var/backups/db/` (`db_16606_YYYYMMDD_HHMMSS.sql.gz`)
- **Retensi:** file backup lebih dari 7 hari dihapus otomatis (`-mtime +7 -delete`)
- **File log:** `/var/log/db_backup.log`
- **Jadwal Cron (`root`):** `0 2 * * * /usr/local/bin/backup_db.sh >> /var/log/db_backup.log 2>&1` (02.00 UTC / 09.00 WIB)

Backup manual & verifikasi:
```bash
sudo /usr/local/bin/backup_db.sh
ls -lh /var/backups/db
sudo cat /var/log/db_backup.log
```

## 5. Prosedur Restore Database (`db_16606`)
1. Cek file backup terbaru:
   ```bash
   ls -lh /var/backups/db
   ```
2. Kosongkan atau buat ulang database tujuan jika melakukan pemulihan penuh:
   ```bash
   sudo mysql --defaults-extra-file=/root/.my.cnf -e "DROP DATABASE IF EXISTS db_16606; CREATE DATABASE db_16606;"
   ```
3. Restore arsip backup (ganti `<NAMA_FILE>.sql.gz` sesuai file yang tersedia):
   ```bash
   zcat /var/backups/db/<NAMA_FILE>.sql.gz | sudo mysql --defaults-extra-file=/root/.my.cnf db_16606
   ```
4. Verifikasi tabel dan isi data:
   ```bash
   sudo mysql --defaults-extra-file=/root/.my.cnf -e "SHOW TABLES FROM db_16606;"
   sudo mysql --defaults-extra-file=/root/.my.cnf -e "SELECT * FROM db_16606.mahasiswa LIMIT 5;"
   ```
