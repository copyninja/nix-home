# Laptop Memory Tuning (Items 1–3)

Targeted memory tuning for a Debian laptop running **ZRAM** (`zstd`), **MGLRU**, and **THP**.
*(DAMON / DAMOS proactive reclaim will be added separately in a later step.)*

## Files

- `sysctl/99-memory-tuning.conf` — Static sysctl defaults tuned for ZRAM (`swappiness=150`, `page-cluster=0`, `min_free_kbytes=65536`, etc.).
- `tmpfiles.d/memory-tuning.conf` — Boot-time sysfs writes for THP (`madvise`) and MGLRU (`min_ttl_ms=1000`).
- `tmpfiles.d/damon-tuning.conf` — Boot-time `damon_stat` + `damon_reclaim` configuration (Step 4).
- `oom/` — Reference configs for `earlyoom` (Hyprland/tmux) and `systemd-oomd` (GNOME/KDE).
- `tune-memory.sh` — RAM-aware script that inspects `/proc/meminfo` and `/proc/swaps` and generates/applies scaled settings, plus DAMON (`damon-status`, `damon-enable`, `damon-disable`) and OOM (`oom-status`, `oom-install [auto|earlyoom|systemd-oomd]`) helpers.

## Quick Start

1. Inspect current state and preview generated configs:
   ```bash
   ./tune-memory.sh status
   ./tune-memory.sh print
   ```

2. Apply live (without persisting across reboot):
   ```bash
   sudo ./tune-memory.sh apply
   ```

3. Install persistently for boot:
   ```bash
   sudo ./tune-memory.sh install
   ```

> **Important:** Check `/etc/sysctl.d/swap_configure.conf`. Because `swap_configure.conf` sorts alphabetically **after** `99-memory-tuning.conf`, its `vm.min_free_kbytes=1048576` (1 GiB) will override `99-memory-tuning.conf` unless you disable or remove it:
> ```bash
> sudo mv /etc/sysctl.d/swap_configure.conf /etc/sysctl.d/swap_configure.conf.disabled
> sudo sysctl --system
> ```

## Should this live in Home Manager (`~/.config/home-manager`)?

- **For applying kernel/sysctl/sysfs tuning: No.** Home Manager runs as your unprivileged user and manages `$HOME` / user services, while `/etc/sysctl.d/`, `/etc/tmpfiles.d/`, `/proc/sys/vm/*`, and `/sys/kernel/mm/*` require **root** at boot. Native `systemd-sysctl` + `systemd-tmpfiles` is the right mechanism on Debian.
- **For user-space scripts & monitoring tools (like `damo` later): Yes.** You can put `tune-memory.sh` in `~/.local/bin` via Home Manager (or install `damo`/monitoring packages via `home.packages`) if you want convenient status/profiling commands on your `PATH`.
