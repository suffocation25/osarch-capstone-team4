# Runbook 01: Internal Git (Gitea) or Staging Web Server (Nginx) Failure

- **Author:** Kim Amir (`@suffocation25`, Member 1 - Linux & Core Services)
- **Target Node:** `lab01-ubuntu` (`192.168.56.10`)
- **Services Covered:** `gitea.service` (TCP `3000`) and `nginx.service` (TCP `80`)

## 1. Symptom
- Developers cannot clone, pull, or push repositories via `http://192.168.56.10:3000` (`Connection refused` or HTTP `500/502`).
- Designers, PMs, or the founder cannot open the staging preview page at `http://192.168.56.10` from workstation browsers, while `ping 192.168.56.10` still responds.

## 2. Checks
Connect to `lab01-ubuntu` over SSH (`ssh vita@192.168.56.10`) and inspect service health, listening ports, config syntax, and recent logs:
```bash
sudo systemctl status nginx gitea --no-pager
sudo ss -tulpn | grep -E ":(80|3000)\b"
sudo nginx -t
sudo journalctl -u nginx -u gitea -n 40 --no-pager
ls -ld /var/lib/gitea /etc/gitea /var/www/staging
```

## 3. Fix
1. **If a service is stopped or crashed:** fix directory ownership if drifted and restart the units:
   ```bash
   sudo chown -R git:git /var/lib/gitea
   sudo chown root:git /etc/gitea /etc/gitea/app.ini
   sudo systemctl restart gitea nginx
   ```
2. **If `sudo nginx -t` reports a syntax error in `/etc/nginx/`:** correct the invalid directive (or re-run `sudo bash scripts/bash/setup-core-services.sh` to restore the baseline vhost) and reload Nginx:
   ```bash
   sudo nginx -t && sudo systemctl reload nginx
   ```
3. **If repository data or staging files were accidentally deleted/corrupted:** restore from the latest archive in `/srv/pixelsteppe/backups/`:
   ```bash
   ls -lt /srv/pixelsteppe/backups/ | head -n 5
   sudo systemctl stop gitea nginx
   sudo tar -xzf /srv/pixelsteppe/backups/<latest-backup-file>.tar.gz -C /
   sudo chown -R git:git /var/lib/gitea
   sudo systemctl start gitea nginx
   ```

## 4. Verify
Confirm both systemd units report `active` and return valid HTTP headers locally and from a Windows workstation:
```bash
systemctl is-active nginx gitea
curl -sI [http://192.168.56.10](http://192.168.56.10) | head -n 5
curl -sI [http://192.168.56.10:3000](http://192.168.56.10:3000) | head -n 5
```
Expected result: both services print `active` and `curl` returns `HTTP/1.1 200 OK` (or `302 Found` redirect).

## 5. Prevent
- Keep `Restart=always` and `RestartSec=3s` enabled in `/etc/systemd/system/gitea.service` and keep both units enabled on boot (`sudo systemctl enable nginx gitea`).
- Run `sudo nginx -t` before reloading Nginx changes, and verify `/var/log/pixelsteppe-backup.log` confirms nightly `cron` backups are succeeding.
