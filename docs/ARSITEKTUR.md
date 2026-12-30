# Diagram Arsitektur Akhir — Capstone Project Stage 2

```mermaid
flowchart LR
    HOST["Komputer Host Windows\nIP Host-Only: 192.168.16.1\nBrowser & SSH Client (Ed25519)"]

    subgraph VM["VM Ubuntu Server 26.04.1 LTS (Hylmi16606)\nHost-Only: 192.168.16.66 | NAT (enp0s3): 10.0.2.15"]
        direction TB
        SEC["Lapisan Keamanan\nUFW (Firewall Aktif)\nFail2ban (Proteksi SSH)\nOpenSSH (PasswordAuthentication no)"]

        subgraph SVC["Layanan Aktif"]
            DNS["BIND9 (DNS - 16606.local)\n@ | www | admin | mail | webmail\nMX 10 mail.16606.local\nReverse Zone: db.192"]
            WEB["Apache2 (Web Server)\n16606.local & www.16606.local\nadmin.16606.local\n16602.local"]
            DB["MariaDB 11.8.6\ndb_16606 (tabel mahasiswa)\ndb_praktikum | roundcube"]
            FTP["vsftpd (FTP)"]
            MAIL["Postfix & Dovecot\n(SMTP / IMAP)\nmail & webmail.16606.local"]
        end

        subgraph BKP["Backup Otomatis"]
            CRON["Cron (root)\n0 2 * * * UTC (09.00 WIB)"]
            SCRIPT["/usr/local/bin/backup_db.sh\n(/root/.my.cnf - chmod 600)"]
            STORAGE["/var/backups/db/*.sql.gz\nRetensi 7 hari\nLog: /var/log/db_backup.log"]
        end
    end

    HOST -- "SSH Key / HTTP(S) / DNS / FTP / Mail\n(Host-Only 192.168.16.0/24)" --> SEC
    SEC --> DNS
    SEC --> WEB
    SEC --> FTP
    SEC --> MAIL
    WEB --> DB
    CRON --> SCRIPT
    SCRIPT --> DB
    SCRIPT --> STORAGE
```
