# Locoverse NextCloud

Locoverse Nextcloud is a self-hosted NextCloud (Docker + mDNS) that is meant to be run on a local network.

A NextCloud setup for Fedora Linux that acts as a file server for mobile phones (iPhone, Android, GNOME Phosh).
Phones discover the server automatically via mDNS.

## Prerequisites

* Fedora Linux
* Docker and Docker Compose (`sudo dnf install docker docker-compose`)
* Docker service running (`sudo systemctl enable --now docker`)

## Quick Start

### 1. Configure

Edit `.env` to set your preferences:

- `NEXTCLOUD_HOSTNAME` — the `.local` name phones will use (default: `nextcloud-locoverse`)
- `NEXTCLOUD_PORT` — TCP port exposed on the network (default: `20035`)
- `NEXTCLOUD_DATA_DIR` — host directory for uploaded files (default: `/srv/nextcloud/data`)
- `FILESCAN_INTERVAL_MIN` — how often to re-index files added outside NextCloud (default: `15`)
- `MYSQL_ROOT_PASSWORD` / `MYSQL_PASSWORD` — **change these before first run**

### 2. Create the data directory

```bash
sudo mkdir -p /srv/nextcloud/data
```

### 3. Set up mDNS discovery

```bash
chmod +x setup-avahi.sh
sudo ./setup-avahi.sh
```

This sets the hostname and advertises NextCloud on the local network.

### 4. Disable sleep/suspend

Fedora may auto-suspend after inactivity, which would make NextCloud unreachable. Disable it:

```bash
chmod +x setup-nosleep.sh
sudo ./setup-nosleep.sh
```

The script will verify that all sleep targets are masked and report the result.

### 5. Start NextCloud

```bash
docker compose up -d
```

Automatic file scanning is built into the container — no extra setup needed. It runs every `FILESCAN_INTERVAL_MIN` minutes (default: 15).

### 6. Open NextCloud

Visit `http://<NEXTCLOUD_HOSTNAME>.local:<NEXTCLOUD_PORT>` in a browser to complete the initial setup and create your admin account.

## Creating Users

The admin account is created during the initial setup wizard. To add users for each phone/person:

### Via the web UI

1. Log in as admin
2. Go to the user icon (top right) > **Users**
3. Click **New user**
4. Enter a username and password, then click **Create**

### Via the command line

```bash
docker exec -u www-data nextcloud-app php occ user:add --display-name="Jane" jane
```

You will be prompted to set a password. Each user gets their own directory at `<NEXTCLOUD_DATA_DIR>/<username>/files/`.

## Connecting Phones

Point each phone's NextCloud app at:

```
http://nextcloud-locoverse.local:20035
```

(Adjust hostname and port if you changed them in `.env`.)

- **iPhone**: Install "Nextcloud" from the App Store. Enable auto-upload in Settings > Auto Upload.
- **Android**: Install "Nextcloud" from Google Play or F-Droid. Enable auto-upload in Settings > Auto upload.
- **GNOME Phosh**: Use the Nextcloud app (if available via Waydroid) or configure WebDAV in the file manager at `http://nextcloud-locoverse.local:20035/remote.php/dav/files/USERNAME/`.

## Accessing Files on the Host

Uploaded files are stored at the path you set in `NEXTCLOUD_DATA_DIR` (default: `/srv/nextcloud/data`). Files are organized as:

```
/srv/nextcloud/data/<username>/files/
```

You can browse these directly. If you add or modify files from the host side, they will be picked up automatically by the in-container cron job. To trigger an immediate scan:

```bash
docker exec -u www-data nextcloud-app php occ files:scan --all
```

## Verifying the Setup

After completing the Quick Start steps, run through these checks:

### Containers are running

```bash
docker compose ps
```

Both `nextcloud-app` and `nextcloud-db` should show status "Up".

### mDNS discovery works

From another device on the same network (phone, laptop, etc.):

```bash
ping nextcloud-locoverse.local
```

You should get replies. On phones, simply opening `http://nextcloud-locoverse.local:20035` in a browser is enough to confirm.

### Web UI is accessible

Open `http://nextcloud-locoverse.local:20035` in a browser from another device. You should see the NextCloud setup wizard (on first run) or the login page.

### File scan cron is active

```bash
docker exec nextcloud-app crontab -u www-data -l
```

You should see a line containing `files:scan --all`.

### Phone auto-upload works

1. Install the NextCloud app on a phone and log in
2. Enable auto-upload in the app's settings
3. Take a photo or wait for existing photos to upload
4. On the server, check that files appear at:

```bash
ls /srv/nextcloud/data/<username>/files/
```

### Host-side file indexing works

1. Copy a file into a user's directory on the host:

```bash
sudo cp /tmp/testfile.txt /srv/nextcloud/data/<username>/files/
sudo chown www-data:www-data /srv/nextcloud/data/<username>/files/testfile.txt
```

2. Either wait for the cron interval or trigger an immediate scan:

```bash
docker exec -u www-data nextcloud-app php occ files:scan --all
```

3. The file should now appear in the NextCloud web UI.

## Stopping / Restarting

```bash
docker compose down      # stop
docker compose up -d     # start
docker compose restart   # restart
```

## Useful Commands

```bash
# View NextCloud logs
docker logs nextcloud-app

# Run a manual file scan
docker exec -u www-data nextcloud-app php occ files:scan --all

# Check mDNS advertisement
avahi-browse -a
```


