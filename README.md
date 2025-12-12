# Downloads Cleaner

A small Zig utility that deletes all `.torrent` files from Downloads folder on
startup.

## Installation

```bash
git clone https://github.com/aefuente/cdown.git
cd cdown
zig build -p $HOME/.local -Doptimize=ReleaseFast
cp ./service/cdown.service ~/.config/systemd/user
systemctl --user daemon-reload
systemctl --user enable cdown.service
```

By default it scans `~/Downloads` and removes any `.torrent` files it finds.

## Notes

* Files are permanently deleted.
* Make sure your torrent client has already imported the files before running.
