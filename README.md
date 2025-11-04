# Docker Mail Server with Roundcube Webmail

## Overview

A fully automated mail server deployment on Docker featuring **Postfix/Dovecot-based mail services** and **Roundcube Webmail UI**. This project sets up a complete mail infrastructure with Nginx reverse proxy and domain-based SSL configuration.

<img src="2.png" width="600">

---

## Project Overview
This project installs and configures:

- **Docker Mail Server** (`registry.homayouni.info/docker-mailserver/docker-mailserver:latest`)
- **Roundcube Mail Web UI** (`registry.homayouni.info/roundcube/roundcubemail:latest`)
- **Nginx Reverse Proxy (nginx-rp)** auto-configured for HTTPS

It’s designed for self‑hosting and works only on **Ubuntu (focal, jammy, noble)** versions: `20.04`, `22.04`, and `24.04`.

---

## Features
- Full mail server suite (SMTP, IMAP, POP3)
- Roundcube webmail interface on port **8080**
- Automatic domain setup & SSL reverse proxy
- Default admin mail created automatically
- Dockerized build, simple to maintain

---

## Requirements
- Root privileges
- Ubuntu Linux 20.04 / 22.04 / 24.04 (Focal, Jammy, Noble)
- Internet access (for GitLab repositories)
- Docker & Docker Compose (automatically installed by script)

---

## Installation
Clone the repository to your desired location:

```bash
# git clone https://gitlab.homayouni.info/homayouni/docker-mailserver-roundcubemail
# cd docker-mailserver-roundcubemail
```

Then run the setup script:

```bash
# bash docker-mailserver-roundcubemail.sh
```

You’ll be prompted for your **domain name** (e.g. `mail.example.com`).

This script automatically:
1. Verifies supported Ubuntu version.
2. Installs Docker via the `docker-installer` project.
3. Deploys all containers defined in `docker-compose.yml`.
4. Registers a default mailbox `admin@<your-domain>` with password `123456`.
5. Configures Nginx reverse proxy and SSL certs.

---

## Default Configuration
| Component | Container Name | Ports | Description |
|------------|----------------|--------|--------------|
| Mail Server | `mailserver` | 587, 110, 143 | Handles all mail services |
| Roundcube | `roundcubemail` | 127.0.0.1:8080 | Webmail Interface |
| Nginx Reverse Proxy | `nginx-rp` | 80, 443 | HTTPS front-end proxy |

---

## Default Access
After deployment, you can access your mail server via:

- **Webmail:** `https://<your-domain>`
- **Default email:** `admin@<your-domain-root>`
- **Password:** `123456`

<img src="1.png" width="600">

To add another email account:

```bash
# docker exec -it mailserver bash -c "setup email add test@<your-domain-root> pass123"
```

---

## SSL Certificates
- Certificates are stored in `/opt/nginx-rp/certs/`
- The script links them automatically to `/etc/nginx/certs/` inside the container.

---

## Useful Commands
Check running containers:
```bash
# docker ps
```
Restart mailserver:
```bash
# docker compose restart mailserver
```
Stop all services:
```bash
# docker compose down
```

---

## License

The Hand Project is licensed under the GNU General Public License v3.0 (GPL‑3.0).

You are free to use, modify, and distribute this software, provided that:
- All redistributions must include the same license and attribution.
- Any derivative work must be released under GPL‑3.0 as well.
- There is no warranty; this software is provided “as is”.

For full license terms, see: [https://www.gnu.org/licenses/gpl-3.0.txt](https://www.gnu.org/licenses/gpl-3.0.txt)

---

## Author Notes
This script is part of the **Homayouni.info Infrastructure Toolkit**, a collection of deployment and observability automation utilities designed for reliability and minimal user intervention.

---

## Credits
- **Developed and maintained** – *Iman Homayouni*  
- **Documentation** – *ChatGPT (OpenAI)*  
© 2025 Homayouni.info
