# Detailed Setup Guide

This guide walks you through the complete setup process from scratch.

## Step 1: System Preparation

### Install Docker
```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add user to docker group
sudo usermod -aG docker $USER

# Re-login for group changes to take effect
```

### Install Docker Compose
```bash
# Download latest version
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose

# Make executable
sudo chmod +x /usr/local/bin/docker-compose

# Verify
docker-compose --version
```

## Step 2: Environment Configuration

### Get Your User ID
```bash
# Find your PUID and PGID
id

# Output example:
# uid=1000(username) gid=1000(username)
# Use 1000 for both PUID and PGID in .env file
```

### Create .env File
```bash
cp .env.example .env
nano .env
```

Fill in these critical values:
- PUID and PGID (from above)
- TZ (your timezone)
- MEDIA_ROOT (e.g., /home/username)
- DOMAIN (your domain name)

### Get Plex Claim Token
1. Go to https://plex.tv/claim
2. Login with your Plex account
3. Copy the claim token
4. Paste in .env as PLEX_CLAIM
5. **Important**: Token expires in 4 minutes, so do this right before starting Plex

## Step 3: Directory Setup

```bash
# Create media directories
mkdir -p ~/Media/Movies
mkdir -p ~/Media/TV\ Shows
mkdir -p ~/Media/Music
mkdir -p ~/Media/Photos
mkdir -p ~/Media/Downloads
mkdir -p ~/Media/Backups

# Set permissions
chmod -R 755 ~/Media
```

## Step 4: Deploy Services

```bash
# Navigate to project directory
cd /path/to/mediastack-portfolio

# Pull all images
docker-compose pull

# Start services
docker-compose up -d

# Verify all services are running
docker-compose ps
```

Expected output: All services should show "Up" status.

## Step 5: Initial Service Configuration

### Plex Setup (http://server-ip:32400/web)
1. Sign in with Plex account
2. Name your server
3. Add libraries:
   - Movies: /media (Movies folder)
   - TV Shows: /media (TV Shows folder)
   - Music: /media (Music folder)
4. Complete wizard

### Prowlarr Setup (http://server-ip:9696)
1. Complete initial setup
2. Settings → Indexers → Add Indexer
3. Add your preferred indexers
4. Settings → Apps → Add Application
   - Add Radarr (http://radarr:7878)
   - Add Sonarr (http://sonarr:8989)
   - Add Lidarr (http://lidarr:8686)
5. Copy API keys for later use

### Radarr Setup (http://server-ip:7878)
1. Settings → Media Management
   - Root Folder: /movies
   - Enable "Rename Movies"
2. Settings → Download Clients
   - Add qBittorrent
   - Host: qbittorrent
   - Port: 8083
3. Settings → General
   - Copy API Key for later

### Sonarr Setup (http://server-ip:8989)
1. Settings → Media Management
   - Root Folder: /tv
   - Enable "Rename Episodes"
2. Settings → Download Clients
   - Add qBittorrent (same as Radarr)
3. Settings → General
   - Copy API Key

### Lidarr Setup (http://server-ip:8686)
Same process as Radarr/Sonarr but for music:
- Root Folder: /music
- Download client: qBittorrent

### Bazarr Setup (http://server-ip:6767)
1. Settings → Sonarr → Add
   - Address: http://sonarr:8989
   - API Key: (from Sonarr)
2. Settings → Radarr → Add
   - Address: http://radarr:7878
   - API Key: (from Radarr)
3. Settings → Providers
   - Add subtitle providers

### Overseerr Setup (http://server-ip:5055)
1. Sign in with Plex account
2. Settings → Plex → Sync Libraries
3. Settings → Services → Add Radarr
   - Server: http://radarr:7878
   - API Key: (from Radarr)
4. Settings → Services → Add Sonarr
   - Server: http://sonarr:8989
   - API Key: (from Sonarr)

### Homepage Setup (http://server-ip:3005)
Add API keys to .env file:
```bash
HOMEPAGE_VAR_RADARR_API_KEY=your-radarr-key
HOMEPAGE_VAR_SONARR_API_KEY=your-sonarr-key
HOMEPAGE_VAR_PLEX_TOKEN=your-plex-token
# ... etc
```

Then restart homepage:
```bash
docker-compose restart homepage
```

## Step 6: Test the Pipeline

1. Open Overseerr
2. Search for a movie
3. Request it
4. Monitor:
   - Radarr: Should add movie
   - Prowlarr: Searches indexers
   - qBittorrent: Starts download
   - Radarr: Imports when complete
   - Plex: Updates library

## Step 7: External Access (Optional)

### Option A: Nginx Reverse Proxy
```bash
# Install Nginx
sudo apt install nginx

# Copy configuration
sudo cp nginx/mediastack-example.conf /etc/nginx/sites-available/mediastack

# Edit with your details
sudo nano /etc/nginx/sites-available/mediastack

# Enable
sudo ln -s /etc/nginx/sites-available/mediastack /etc/nginx/sites-enabled/

# Test and restart
sudo nginx -t
sudo systemctl restart nginx
```

### Option B: Cloudflare Tunnel
More secure than port forwarding:
1. Install cloudflared
2. Authenticate with Cloudflare
3. Create tunnel to local services
4. No port forwarding needed

## Step 8: Security Hardening

```bash
# Enable firewall
sudo ufw enable

# Allow SSH
sudo ufw allow 22/tcp

# Allow HTTP/HTTPS (if using reverse proxy)
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Optionally allow Plex directly
sudo ufw allow 32400/tcp
```

## Step 9: Enable Auto-Start

```bash
# Docker services auto-start by default with restart: unless-stopped

# Enable Docker service on boot
sudo systemctl enable docker
```

## Troubleshooting Initial Setup

### Services won't start
```bash
# Check logs
docker-compose logs [service-name]

# Common issues:
# - Wrong PUID/PGID
# - Missing directories
# - Port conflicts
# - Insufficient permissions
```

### Can't access web interfaces
```bash
# Check if service is listening
docker-compose ps
netstat -tulpn | grep [port]

# Check firewall
sudo ufw status
```

### Permission errors
```bash
# Fix ownership
sudo chown -R $USER:$USER config/
sudo chown -R $USER:$USER ~/Media/
```

## Next Steps

- Configure quality profiles in Radarr/Sonarr
- Add more indexers in Prowlarr
- Set up automated backups in Duplicati
- Invite family members to Plex
- Enable Overseerr for content requests

## Recommended Reading

- [TRaSH Guides](https://trash-guides.info/) - Quality profiles
- [Servarr Wiki](https://wiki.servarr.com/) - In-depth *arr documentation
- [Plex Support](https://support.plex.tv/) - Plex configuration
