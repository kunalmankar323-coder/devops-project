# DevOps Project

Flask app deployed behind nginx on Ubuntu, with SSH hardening, a firewall, monitoring and a reproducible setup script.

## Features
- Base deployment (systemd + nginx)
- Firewall documentation
- Health monitoring script

## Architecture

~~~
Client -> UFW (22, 80, 443) -> nginx :80 -> gunicorn/Flask 127.0.0.1:8000
~~~

- nginx is the only public web entry point and acts as a reverse proxy.
- The app listens on localhost only and runs as the unprivileged user `appsvc` under systemd.
- Settings (name, environment, port) come from `/etc/myapp/myapp.env`.

## Repository layout

~~~
app/       Flask app and requirements
config/    env file, systemd unit, nginx config, SSH hardening config
scripts/   setup.sh and monitor.sh
docs/      firewall documentation
~~~

## Setup

~~~
git clone https://github.com/kunalmankar323-coder/devops-project.git
cd devops-project
sudo ./scripts/setup.sh
curl http://localhost/health
~~~

setup.sh installs packages, creates the service user, deploys the app, starts the systemd service, configures nginx and enables the firewall. It is safe to run more than once.

## Monitoring

~~~
./scripts/monitor.sh
~~~

Checks disk, memory, CPU and the /health endpoint, logs to logs/monitor.log and prints a WARN line when a threshold (default 80%) is exceeded or the app is down. Thresholds can be set with the DISK_MAX, MEM_MAX and CPU_MAX environment variables.

## Security

- SSH: key-based login only, password login and root login disabled (config/sshd-hardening.conf).
- Firewall: UFW default deny incoming, allowing only ports 22, 80 and 443 (docs/firewall.md).
- The app runs as the non-login user `appsvc`, and its config file is readable only by root and appsvc.
