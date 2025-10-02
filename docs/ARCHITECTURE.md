# System Architecture

## Overview Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    External Users                            │
│              (Family, Friends, Remote Access)               │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
              ┌──────────────────┐
              │   Nginx Proxy    │
              │  SSL/TLS (443)   │
              │   HTTP (80)      │
              └────────┬─────────┘
                       │
        ┌──────────────┼──────────────┐
        │              │              │
        ▼              ▼              ▼
   ┌────────┐    ┌──────────┐   ┌──────────┐
   │  Plex  │    │Overseerr │   │ Homepage │
   │ :32400 │    │  :5055   │   │  :3005   │
   └────┬───┘    └────┬─────┘   └──────────┘
        │             │
        │             ▼
        │      ┌─────────────────┐
        │      │  Content Mgmt   │
        │      │   (*arr Suite)  │
        │      ├─────────────────┤
        │      │ Radarr   :7878  │
        │      │ Sonarr   :8989  │◄─┐
        │      │ Lidarr   :8686  │  │
        │      │ Bazarr   :6767  │  │
        │      └────┬────────────┘  │
        │           │               │
        │           ▼               │
        │      ┌──────────┐         │
        │      │ Prowlarr │─────────┘
        │      │  :9696   │ (Indexer Proxy)
        │      └────┬─────┘
        │           │
        │           ▼
        │    ┌──────────────┐
        └───►│ qBittorrent  │
             │    :8083     │
             └──────┬───────┘
                    │
                    ▼
            ┌───────────────┐
            │  Media Files  │
            │   Storage     │
            └───────────────┘
                    │
        ┌───────────┼───────────┐
        ▼           ▼           ▼
   ┌────────┐  ┌─────────┐  ┌─────────┐
   │ Movies │  │TV Shows │  │  Music  │
   └────────┘  └─────────┘  └─────────┘
```

## Data Flow

### 1. Content Request Flow
```
User (Overseerr) → Request Content
                 ↓
         Radarr/Sonarr → Add to monitoring
                 ↓
         Prowlarr → Search indexers
                 ↓
         qBittorrent → Download
                 ↓
         Radarr/Sonarr → Import & organize
                 ↓
         Plex → Update library
                 ↓
         User → Stream content
```

### 2. Automation Pipeline
```
New Episode Released
         ↓
Sonarr detects (via Prowlarr indexers)
         ↓
Triggers download (qBittorrent)
         ↓
Monitor download progress
         ↓
Import when complete
         ↓
Rename & organize files
         ↓
Notify Plex to scan
         ↓
Bazarr downloads subtitles
         ↓
Content ready for streaming
```

## Network Architecture

### External Access Layer
```
Internet
    │
    ├─► Port 443 (HTTPS) ──► Nginx ──► Internal Services
    │
    └─► Port 80 (HTTP) ───► Nginx ──► Redirect to HTTPS
```

### Internal Docker Network
```
mediastack-network (bridge)
    │
    ├─► plex (host network mode - direct access)
    │
    ├─► radarr (:7878)
    ├─► sonarr (:8989)
    ├─► lidarr (:8686)
    ├─► bazarr (:6767)
    ├─► prowlarr (:9696)
    ├─► qbittorrent (:8083, :6881)
    │
    ├─► overseerr (:5055)
    ├─► airsonic (:4040)
    ├─► photoprism (:2342)
    ├─► tautulli (:8181)
    │
    ├─► homepage (:3005)
    ├─► duplicati (:8200)
    └─► watchtower (background)
```

## Storage Architecture

### Volume Mounts
```
Host System
    │
    ├── /home/user/Media/
    │   ├── Movies/          → radarr:/movies, plex:/media
    │   ├── TV Shows/        → sonarr:/tv, plex:/media
    │   ├── Music/           → lidarr:/music, airsonic:/music
    │   ├── Photos/          → photoprism:/photoprism/originals
    │   ├── Downloads/       → qbittorrent:/downloads, *arr:/downloads
    │   └── Backups/         → duplicati:/backups
    │
    └── /path/to/mediastack/
        └── config/
            ├── plex/        → Container configs
            ├── radarr/
            ├── sonarr/
            └── [other services]/
```

## Service Communication

### API Integration
```
Homepage Dashboard
    ├─► Radarr API (stats & controls)
    ├─► Sonarr API (stats & controls)
    ├─► Lidarr API (stats & controls)
    ├─► Prowlarr API (indexer status)
    ├─► Plex API (library stats)
    ├─► Tautulli API (viewing stats)
    └─► qBittorrent API (download stats)

Overseerr
    ├─► Plex (authentication & library)
    ├─► Radarr (movie requests)
    └─► Sonarr (TV requests)

*arr Suite
    ├─► Prowlarr (indexer proxy)
    └─► qBittorrent (download client)
```

## Security Layers

### 1. Network Security
- Internal Docker bridge network
- Nginx reverse proxy for external access
- SSL/TLS encryption (Let's Encrypt)
- Firewall rules (UFW/iptables)

### 2. Application Security
- Service-level authentication
- API key protection
- Admin tools on internal network only
- Public services limited to streaming

### 3. Data Security
- Automated backups (Duplicati)
- Configuration persistence
- Volume mount validation
- Regular security updates (Watchtower)

## High Availability Features

### Auto-Recovery
```
Watchtower
    └─► Daily updates (4 AM)
        └─► Auto-restart with new images

Service Restart Policies
    └─► restart: unless-stopped
        └─► Automatic recovery from crashes

Health Monitoring
    ├─► Tautulli (Plex monitoring)
    ├─► Homepage (service status)
    └─► System resource monitoring
```

### Backup Strategy
```
Duplicati
    ├─► Schedule: Daily 2 AM
    ├─► Target: Local + Cloud (optional)
    ├─► Retention: Last 30 backups
    └─► Includes: configs, databases, metadata
```

## Performance Optimization

### Resource Allocation
- Plex: Hardware transcoding (if GPU available)
- qBittorrent: Bandwidth limits configurable
- PhotoPrism: AI processing during off-hours
- Watchtower: Updates during low-usage hours

### Caching Strategy
- Plex metadata caching
- Nginx proxy caching for static assets
- PhotoPrism thumbnail generation
- Homepage dashboard caching

## Technology Stack

| Layer | Technology |
|-------|------------|
| **Orchestration** | Docker Compose |
| **Containerization** | Docker |
| **Reverse Proxy** | Nginx |
| **SSL/TLS** | Let's Encrypt |
| **Media Server** | Plex |
| **Automation** | Radarr, Sonarr, Lidarr, Bazarr |
| **Indexing** | Prowlarr |
| **Downloads** | qBittorrent |
| **Requests** | Overseerr |
| **Music** | Airsonic-Advanced |
| **Photos** | PhotoPrism |
| **Monitoring** | Tautulli |
| **Dashboard** | Homepage |
| **Backups** | Duplicati |
| **Updates** | Watchtower |

## Scalability

### Horizontal Scaling Options
- Add more Plex servers for load distribution
- Multiple download clients (qBittorrent instances)
- Separate *arr instances for different libraries
- Distributed storage (NAS/SAN integration)

### Vertical Scaling
- Increase container resource limits
- Add hardware transcoding GPUs
- Expand storage capacity
- Optimize network bandwidth
