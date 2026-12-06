# Post-install suggestions

Optional tweaks and periodic checks that are not applied automatically by `install.sh` because they depend on the machine, workload, or personal preference. Review this checklist after replicating the setup on a new install.

## 1. Prevent DrKonqi coredump storms & cap crash dumps

Frequent aborts from local dev/test binaries can trigger `drkonqi-coredump-processor` timeouts, pile up `drkonqi-coredump-launcher` processes in RAM, and accumulate gigabytes in `/var/lib/systemd/coredump`.

Mask the KDE crash handlers (if you do not want crash popups) and cap coredump storage:

```bash
systemctl --user mask --now drkonqi-coredump-launcher.socket
sudo systemctl mask drkonqi-coredump-processor@.service

sudo mkdir -p /etc/systemd/coredump.conf.d
sudo tee /etc/systemd/coredump.conf.d/10-limit.conf >/dev/null <<'EOF'
[Coredump]
MaxUse=256M
ExternalSizeMax=256M
EOF
```

To clean up existing dumps and failed units later:

```bash
sudo rm -f /var/lib/systemd/coredump/*
sudo systemctl reset-failed
```

## 2. Raise inotify limits & enable BBR congestion control

Editors, AI agents, and dev file watchers can hit Fedora's default `max_user_instances=256`. BBR with Fair Queueing (`fq`) also keeps network latency smoother under concurrent transfers.

```bash
echo tcp_bbr | sudo tee /etc/modules-load.d/bbr.conf >/dev/null
sudo modprobe tcp_bbr

sudo tee /etc/sysctl.d/99-desktop-tuning.conf >/dev/null <<'EOF'
# Higher inotify limits for editors, agents, and dev file watchers
fs.inotify.max_user_instances = 1024
fs.inotify.max_user_watches = 524288

# BBR congestion control with Fair Queueing
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
EOF

sudo sysctl -p /etc/sysctl.d/99-desktop-tuning.conf
```

## 3. Use `noatime` on Btrfs mounts

Fedora mounts `/` and `/home` with `relatime` by default. Switching to `noatime` avoids unnecessary CoW metadata writes on SSDs.

Back up `/etc/fstab` first, replace `relatime` with `noatime` (or append `,noatime`) on your Btrfs mount lines, then verify and remount:

```bash
sudo cp -a /etc/fstab /etc/fstab.bak
# Edit /etc/fstab so Btrfs mount options include noatime, e.g.:
#   subvol=root,compress=zstd:1,noatime
#   subvol=home,compress=zstd:1,noatime
sudo findmnt --verify --tab-file=/etc/fstab
sudo systemctl daemon-reload
sudo mount -o remount,noatime /
sudo mount -o remount,noatime /home
```

## 4. Exclude dev & download folders from Baloo

Plasma's Baloo file indexer defaults to `Documents`, `Pictures`, `Videos`, and `Music`, but explicitly excluding dev/cache directories prevents heavy background indexing if you ever widen the scope:

```bash
kwriteconfig6 --file baloofilerc --group General --key 'exclude folders[$e]' \
  '$HOME/developer/,$HOME/Downloads/,$HOME/.t3/'
```

## 5. Trim unused boot services (machine-dependent)

Check for services that run or fail needlessly on your hardware:

- **Non-hybrid desktop Intel CPUs** (no LP-island / E-cores): `intel_lpmd.service` exits with status 2 at boot and can be disabled:
  ```bash
  sudo systemctl disable --now intel_lpmd.service
  ```
- **Occasional local LLMs:** keep `ollama.service` disabled at boot so it doesn't hold idle RAM, and start it only when needed (`sudo systemctl start ollama`):
  ```bash
  sudo systemctl disable --now ollama.service
  ```
- **Docker (optional):** if you don't want Docker running at boot, disable `docker.service` and enable `docker.socket` for on-demand activation (or keep `docker.service` enabled if you prefer it always up).

## 6. Optional & periodic maintenance

- **Prune unreferenced pnpm packages:** `pnpm store prune`
- **Clean leftover repo backups after upgrades:** check `ls /etc/yum.repos.d/*.rpm*` and remove unneeded `.rpmnew`/`.rpmsave` files.
- **DNS-over-TLS (optional):** configure DoT in `/etc/systemd/resolved.conf.d/` if you want encrypted DNS instead of your router's default.
- **Btrfs snapshots + swapfile:** if you later add root snapshots (Snapper/btrbk) alongside a swapfile, place the swapfile in its own `@swap` subvolume so it does not block root snapshots.
- **Dual-boot GRUB timeout:** adjust `GRUB_TIMEOUT` in `/etc/default/grub` to match how long you want the boot menu to wait.
