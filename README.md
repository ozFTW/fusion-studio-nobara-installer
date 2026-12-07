# 🧪 Fusion Studio 21 on Nobara / Fedora (Unofficial Installer)

**Get Blackmagic Fusion Studio 21.0.3 running on Nobara / Fedora with KDE Plasma 6.**
This script-based workaround solves the `zlib-ng` compatibility issue that prevents
Fusion's official Linux installer from working on Fedora-based systems.

---

## ⚠️ What This Is

Blackmagic's `.run` installer does **not** work on Nobara/Fedora out of the box. It fails due to:

- Missing stock `zlib` (Nobara/Fedora ship `zlib-ng`)
- Incompatible or obsoleted dependencies
- Lack of a proper install script for modern Fedora-based systems

This provides a safe workaround using a local zlib shim and manual extraction.
Each version installs to its own folder, e.g. `/opt/BlackmagicDesign/Fusion21.2.1`.
The installer then offers to point the stable link `/opt/BlackmagicDesign/Fusion21` at it.

---

## ❗ What You'll Need

- The `.run` installer from [Blackmagic's support page](https://www.blackmagicdesign.com/support/)
  > Example filename: `Blackmagic_Fusion_Studio_Linux_21.0.3_installer.run`
- Required packages:
  ```bash
  sudo dnf install squashfs-tools rpm cpio wget
  ```

---

## 🚀 Install Steps

Only one script needs to be run directly — everything else lives in `scripts/`
and is called automatically.

```bash
./install.sh
```

It auto-detects any `Blackmagic_Fusion_*_Linux_*_installer.run` file sitting
next to it (Fusion Studio or Fusion Render Node, any version) and prompts you
to pick one if there's more than one. You can also point it at a specific
installer explicitly:

```bash
./install.sh Blackmagic_Fusion_Studio_Linux_21.1_installer.run
```

To switch between installed versions later (re-points the `Fusion21` / `FusionRenderNode21` link):

```bash
./select-fusion.sh
```

Then launch from your app menu ("Fusion Studio 21" / "Fusion Render Node 21")
or directly:

```bash
./scripts/run-fusion.sh /opt/BlackmagicDesign/Fusion21
```

### What's in `scripts/`

- `extract-fusion-installer.sh` — unpacks the `.run` payload into `/opt/BlackmagicDesign/...`
- `install-zlib-shim.sh` — sets up the stock-zlib runtime Fusion needs on Fedora/Nobara
- `install-desktop-entry.sh` — installs the application-menu launcher
- `link-fusion.sh` — creates/updates the stable version link (moves an old unversioned folder aside to `*_previous`)
- `run-fusion.sh` — launches an installed Fusion product with the zlib shim
- `desktop-entry.template` — the `.desktop` template used by `install-desktop-entry.sh`

You normally won't call these directly; `install.sh` runs them in order.

---

## ⚠️ Known Issues

- **FBX plugin warning**: Appears at launch. Likely safe to ignore unless working with FBX directly.
- **Window spans across multiple monitors**: Fusion may launch slightly misaligned on multi-monitor KDE setups.

---

## 📎 Notes

- Verified against the real `21.0.3` installer: main binary is `Fusion`, app icon is
  `blackmagic-Fusion21.png`, and the payload is a gzip SquashFS embedded in the `.run`.
- `extract-fusion-installer.sh` finds the SquashFS by scanning for its superblock and
  unsquashes it directly from the `.run` (no `binwalk`, no 3.7 GB temp dump).
