# 🎬 Comprehensive Home Media Server Stack

A production-ready, fully automated home media server infrastructure built with Docker, featuring 15 integrated services for complete media management, streaming, and automation.

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Docker Compose](https://img.shields.io/badge/Docker_Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![Nginx](https://img.shields.io/badge/Nginx-009639?style=for-the-badge&logo=nginx&logoColor=white)

## 📸 Dashboard Preview

The Homepage dashboard provides a unified view of all 15 services organized by category:

**📊 Server Status Bar:**
- Real-time CPU usage (55%)
- Memory utilization (7.7GB)
- Disk space (86.8GB free)
- System uptime (12h 37m)

**🎬 Media Streaming:**
- Plex Media Server - Stream movies, TV shows, and music
- Overseerr - Request movies and TV shows
- Airsonic Music - Stream your music collection
- PhotoPrism - AI-powered photo management

**🎯 Content Management:**
- Radarr - Movie collection manager
- Sonarr - TV series collection manager
- Lidarr - Music collection manager
- Prowlarr - Indexer proxy manager

**⚙️ System Management:**
- qBittorrent - Torrent download client
- Bazarr - Subtitle management
- Tautulli - Plex monitoring and statistics
- Duplicati - Backup solution

**🔗 Quick Links:**
- Developer tools (GitHub)
- Social media shortcuts
- Entertainment links

> 💡 **Screenshot available in live demo** - Dashboard features theme switching (light/dark mode) and responsive design.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
  - [Detailed Architecture Documentation](docs/ARCHITECTURE.md)
- [Services](#services)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [Network Setup](#network-setup)
- [Security](#security)
- [Maintenance](#maintenance)
- [Troubleshooting](#troubleshooting)
- [License](#license)

## 🎯 Overview

This is a **complete, production-tested** home media server infrastructure that provides:

- **Automated Content Management**: Request → Download → Organize → Stream pipeline
- **Multi-Format Support**: Movies, TV shows, music, and photos
- **Family-Friendly**: Secure external access for family and friends
- **Self-Maintaining**: Automatic updates, backups, and monitoring
- **Professional Quality**: Enterprise-grade Docker infrastructure

### Why This Stack?

- ✅ **Battle-Tested**: Running in production with 15+ services
- ✅ **Fully Integrated**: All services communicate seamlessly
- ✅ **Security-First**: Nginx reverse proxy, SSL/TLS, authentication
- ✅ **Well-Documented**: Comprehensive setup guides and troubleshooting
- ✅ **Modular**: Use all services or pick what you need

## ✨ Features

### Core Capabilities
- 🎬 **Automated Movie Management** (Radarr)
- 📺 **TV Show Automation** (Sonarr)
- 🎵 **Music Collection Management** (Lidarr)
- 📝 **Subtitle Automation** (Bazarr)
- 🔍 **Smart Content Discovery** (Prowlarr)
- 📥 **Intelligent Downloads** (qBittorrent)

### Streaming & Access
- 🎞️ **Professional Media Streaming** (Plex)
- 🎶 **Music Streaming** (Airsonic)
- 📸 **AI-Powered Photo Management** (PhotoPrism)
- 🎫 **User Request System** (Overseerr)

### System Management
- 📊 **Service Dashboard** (Homepage)
- 📈 **Usage Statistics** (Tautulli)
- 💾 **Automated Backups** (Duplicati)
- 🔄 **Auto-Updates** (Watchtower)

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    External Users (Family)                   │
│              (Plex, Overseerr, Music, Photos)               │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
              ┌──────────────┐
              │ Nginx Proxy  │ (SSL/TLS Termination)
              │   Port 443   │
              └──────┬───────┘
                     │
    ┌────────────────┼────────────────┐
    │                │                │
    ▼                ▼                ▼
┌─────────┐   ┌──────────┐    ┌──────────┐
│  Plex   │   │Overseerr │    │ Homepage │
│ :32400  │   │  :5055   │    │  :3005   │
└────┬────┘   └────┬─────┘    └──────────┘
     │             │
     │             ▼
     │      ┌─────────────┐
     │      │  Radarr     │◄──┐
     │      │  Sonarr     │   │
     │      │  Lidarr     │   ├─ Automation Suite
     │      │  Bazarr     │   │
     │      └─────┬───────┘   │
     │            │           │
     │            ▼           │
     │      ┌──────────┐     │
     │      │Prowlarr  │─────┘
     │      └─────┬────┘
     │            │
     │            ▼
     │     ┌──────────────┐
     └────►│ qBittorrent  │
           │   :8083      │
           └──────┬───────┘
                  │
                  ▼
           ┌──────────────┐
           │ Media Files  │
           │  Storage     │
           └──────────────┘
```

## 🧩 Services

### Media Streaming
| Service | Port | Purpose | External Access |
|---------|------|---------|-----------------|
| Plex | 32400 | Core streaming platform | ✅ Yes |
| Airsonic | 4040 | Music streaming server | ✅ Yes |
| PhotoPrism | 2342 | Photo management & AI | ✅ Yes |

### Content Automation (*arr Suite)
| Service | Port | Purpose | External Access |
|---------|------|---------|-----------------|
| Radarr | 7878 | Movie automation | ⚠️ Admin only |
| Sonarr | 8989 | TV show automation | ⚠️ Admin only |
| Lidarr | 8686 | Music automation | ⚠️ Admin only |
| Bazarr | 6767 | Subtitle automation | ⚠️ Admin only |
| Prowlarr | 9696 | Indexer management | ⚠️ Admin only |

### Download & Request
| Service | Port | Purpose | External Access |
|---------|------|---------|-----------------|
| qBittorrent | 8083 | Download client | ⚠️ Admin only |
| Overseerr | 5055 | Request system | ✅ Yes |

### System Services
| Service | Port | Purpose | External Access |
|---------|------|---------|-----------------|
| Homepage | 3005 | Service dashboard | ✅ Yes |
| Tautulli | 8181 | Plex monitoring | ⚠️ Admin only |
| Duplicati | 8200 | Backup management | ⚠️ Admin only |
| Watchtower | - | Auto-updater | ❌ Background |

## 📦 Prerequisites

### System Requirements
- **OS**: Linux (Ubuntu 20.04+ recommended)
- **CPU**: 4+ cores recommended
- **RAM**: 8GB minimum, 16GB recommended
- **Storage**:
  - 50GB+ for Docker volumes and configs
  - Separate storage for media (size depends on your library)
- **Network**: Static IP recommended for server

### Software Dependencies
```bash
# Docker Engine (v20.10+)
docker --version

# Docker Compose (v2.0+)
docker-compose --version

# Optional but recommended
nginx --version  # For reverse proxy
```

### Skills Required
- Basic Linux command line
- Docker fundamentals
- Basic networking knowledge (port forwarding, DNS)
- Domain management (if using custom domain)

## 🚀 Quick Start

### 1. Clone Repository
```bash
git clone https://github.com/yourusername/mediastack-portfolio.git
cd mediastack-portfolio
```

### 2. Configure Environment
```bash
# Copy environment template
cp .env.example .env

# Edit with your settings
nano .env
```

**Required settings:**
- `PUID`/`PGID` - Run `id` command to find yours
- `TZ` - Your timezone (e.g., America/New_York)
- `MEDIA_ROOT` - Path to your media storage
- `DOMAIN` - Your domain name
- `PLEX_CLAIM` - Get from https://plex.tv/claim

### 3. Create Directory Structure
```bash
# Create media directories
mkdir -p ~/Media/{Movies,TV\ Shows,Music,Photos,Downloads,Backups}

# Set permissions
chmod -R 755 ~/Media
```

### 4. Deploy Services
```bash
# Start all services
docker-compose up -d

# Check status
docker-compose ps
```

### 5. Initial Configuration

**Access services at:**
- Plex: `http://your-server-ip:32400/web`
- Radarr: `http://your-server-ip:7878`
- Sonarr: `http://your-server-ip:8989`
- Overseerr: `http://your-server-ip:5055`

**Configure in this order:**
1. Plex - Complete initial setup, claim server
2. Prowlarr - Add indexers
3. Radarr/Sonarr/Lidarr - Connect to Prowlarr and qBittorrent
4. Overseerr - Connect to Plex and *arr services
5. Homepage - Add API keys for widgets

## ⚙️ Configuration

### Service Integration

After deployment, configure service connections:

1. **Prowlarr → *arr Apps**
   - Settings → Apps → Add Application
   - Add Radarr, Sonarr, Lidarr
   - Use API keys from each service

2. **qBittorrent → *arr Apps**
   - Settings → Download Clients → qBittorrent
   - Host: `qbittorrent`
   - Port: `8083`

3. **Overseerr → Plex**
   - Settings → Plex → Sign in with Plex account
   - Add Radarr/Sonarr servers

### Quality Profiles

Recommended quality settings for Radarr/Sonarr:

- **Preferred**: 1080p Bluray/Web
- **Minimum**: 720p
- **Upgrade**: Until 1080p
- **Cutoff**: 1080p Bluray

### File Organization

```
Media/
├── Movies/              # Radarr managed
│   └── Movie Name (Year)/
│       └── Movie Name (Year) - Quality.mkv
├── TV Shows/            # Sonarr managed
│   └── Show Name/
│       └── Season XX/
│           └── Show - SXXEXX - Episode.mkv
├── Music/               # Lidarr managed
│   └── Artist/
│       └── Album/
├── Photos/              # PhotoPrism scans
└── Downloads/           # Download staging
    ├── movies/
    ├── tv/
    └── music/
```

## 🌐 Network Setup

### Internal Access (LAN)

Services are accessible on your local network:
```
http://server-ip:port
```

### External Access (Internet)

#### Option 1: Nginx Reverse Proxy (Recommended)

```bash
# Copy example configuration
sudo cp nginx/mediastack-example.conf /etc/nginx/sites-available/mediastack

# Edit with your domain and server IP
sudo nano /etc/nginx/sites-available/mediastack

# Enable site
sudo ln -s /etc/nginx/sites-available/mediastack /etc/nginx/sites-enabled/

# Test and reload
sudo nginx -t
sudo systemctl reload nginx
```

#### Option 2: Router Port Forwarding

Forward these ports if not using reverse proxy:
- 32400 (Plex)
- 5055 (Overseerr)
- 3005 (Homepage)

**⚠️ Security Warning**: Always use SSL/TLS for external access!

### SSL/TLS Setup

```bash
# Install certbot
sudo apt install certbot python3-certbot-nginx

# Generate certificates
sudo certbot --nginx -d media.example.com -d plex.example.com

# Auto-renewal is configured automatically
```

### DNS Configuration

Add DNS records (A or CNAME) pointing to your public IP:
```
media.example.com    → your-public-ip
plex.example.com     → your-public-ip
request.example.com  → your-public-ip
```

## 🔒 Security

### Built-in Security Features

✅ **Network Isolation**: Services communicate via internal Docker network
✅ **Authentication**: Service-level login protection
✅ **SSL/TLS**: Encrypted external connections
✅ **Rate Limiting**: Nginx can limit request rates
✅ **Regular Updates**: Watchtower keeps containers current

### Security Best Practices

1. **Strong Passwords**: Use unique, complex passwords for each service
2. **API Key Protection**: Keep API keys in `.env` file (never commit!)
3. **Firewall**: Only expose necessary ports
4. **VPN Access**: Consider VPN for admin tools instead of public access
5. **Regular Backups**: Enable Duplicati automated backups
6. **Monitor Logs**: Check logs for suspicious activity

### Recommended Firewall Rules

```bash
# Allow only necessary ports
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
sudo ufw allow 32400/tcp # Plex (if not using reverse proxy)
sudo ufw enable
```

## 🔧 Maintenance

### Daily Operations

```bash
# Check service status
docker-compose ps

# View logs
docker-compose logs -f [service-name]

# Restart specific service
docker-compose restart [service-name]
```

### Management Script

Use included administration script:

```bash
# Interactive menu
./scripts/docker-admin.sh

# Command line
./scripts/docker-admin.sh start mediastack
./scripts/docker-admin.sh status
./scripts/docker-admin.sh restart plex
```

### Backup Strategy

**Automated** (via Duplicati):
- Schedule: Daily at 2 AM
- Target: Local storage + optional cloud backup
- Retention: Keep last 30 backups

**Manual**:
```bash
# Backup configurations
tar -czf mediastack-backup-$(date +%Y%m%d).tar.gz config/

# Backup .env file (secure location!)
cp .env .env.backup
```

### Updates

**Automatic** (via Watchtower):
- Schedule: Daily at 4 AM
- Cleanup: Removes old images
- Notifications: Optional email alerts

**Manual**:
```bash
# Update all services
docker-compose pull
docker-compose up -d

# Update specific service
docker-compose pull plex
docker-compose up -d plex
```

## 🐛 Troubleshooting

### Common Issues

#### Service Won't Start
```bash
# Check logs
docker-compose logs [service-name]

# Verify configuration
docker-compose config

# Check disk space
df -h
```

#### Permission Errors
```bash
# Fix ownership (replace with your PUID/PGID)
sudo chown -R 1000:1000 config/
sudo chown -R 1000:1000 ~/Media/
```

#### Can't Access Service
```bash
# Verify service is running
docker-compose ps

# Check port binding
netstat -tulpn | grep [port]

# Test local access
curl http://localhost:[port]
```

#### High Resource Usage
```bash
# Check resource consumption
docker stats

# Limit container resources (add to docker-compose.yml)
mem_limit: 2g
cpus: 2
```

### Getting Help

- Check service-specific documentation
- Review docker-compose logs
- Verify network connectivity
- Ensure proper file permissions
- Check disk space availability

## 📊 Performance Tips

- **Transcoding**: Use hardware acceleration if available (Plex GPU support)
- **Storage**: Use SSD for Docker volumes, HDD for media files
- **Network**: Gigabit LAN recommended for smooth streaming
- **RAM**: More RAM = better performance for Plex and metadata operations

## 🎓 Learning Resources

- [Docker Documentation](https://docs.docker.com/)
- [Plex Support](https://support.plex.tv/)
- [TRaSH Guides](https://trash-guides.info/) - Quality profiles and setup
- [Servarr Wiki](https://wiki.servarr.com/) - *arr apps documentation

## 📄 License

This project is provided as-is for educational and personal use.

## ⚠️ Legal Notice

This infrastructure is a tool for managing your personal media collection. Users are responsible for ensuring their use complies with local laws and respects intellectual property rights. The author does not condone piracy or copyright infringement.

## 🙏 Acknowledgments

Built with these amazing open-source projects:
- [Plex](https://www.plex.tv/)
- [LinuxServer.io](https://www.linuxserver.io/) - Docker images
- [Servarr](https://wiki.servarr.com/) - *arr suite
- [PhotoPrism](https://photoprism.app/)
- [Homepage](https://gethomepage.dev/)

---

**Built with ❤️ for the self-hosting community**

*Star this repo if you found it helpful!*
