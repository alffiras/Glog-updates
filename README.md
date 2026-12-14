# Glog updates

Glog checks `latest.json` here and downloads the installer for the newest version (split into parts under 100 MB), then checks it against the SHA-256 in `latest.json` before installing.

## Mac

Install or update Glog on a Mac (Apple silicon or Intel) from Terminal:
```
curl -fsSL https://raw.githubusercontent.com/alffiras/Glog-updates/main/mac/install.sh | bash
```
`mac/install.sh` reads `mac/latest.json`, downloads the zip for that Mac (split into parts under 100 MB under `mac/<version>/<arch>/`), checks it against the SHA-256 there and puts Glog.app in Applications.
