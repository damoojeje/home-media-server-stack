# Screenshots Directory

## Adding Your Dashboard Screenshot

To add your Homepage dashboard screenshot:

1. **Edit the dashboard title** to be generic (remove personal branding)
   - In Homepage config, change title to "Media Server Dashboard"

2. **Take a clean screenshot**
   - Access your dashboard
   - Take a full-width screenshot
   - Save as `homepage-dashboard.png`

3. **Add to repository**
   ```bash
   cp /path/to/your/screenshot.png /home/olabi/mediastack-portfolio/assets/screenshots/homepage-dashboard.png
   cd /home/olabi/mediastack-portfolio
   git add assets/screenshots/homepage-dashboard.png
   git commit -m "Add dashboard screenshot"
   git push
   ```

## Alternative: Use Current Screenshot

If you want to use your current dashboard as-is:

1. Save your screenshot as `homepage-dashboard.png` in this directory
2. The README.md already references it
3. Commit and push

## Other Screenshots to Consider

- Service web interfaces (Radarr, Sonarr, Plex)
- Network architecture diagram
- Nginx configuration example
- Mobile view of Plex/Overseerr
