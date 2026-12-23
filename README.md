# zirconium

[Zirconium](https://github.com/zirconium-dev/zirconium) `latest`, plus Docker,
fish, and the libvirt/QEMU virtualization stack. Published to
`ghcr.io/tdaniely/zirconium` for x86_64 (amd64).

## Install

On an existing bootc system:

```sh
sudo bootc switch ghcr.io/tdaniely/zirconium:latest
sudo systemctl reboot
```

This first switch is checked against your *current* system's policy, which does
not know this key yet. After rebooting into the image, turn on enforcement so
that every later update must be signed with [`signing.pub`](signing.pub):

```sh
sudo bootc switch --enforce-container-sigpolicy ghcr.io/tdaniely/zirconium:latest
```

To verify by hand:

```sh
cosign verify --key signing.pub --insecure-ignore-tlog=true ghcr.io/tdaniely/zirconium:latest
```

(Signatures are not recorded in the public transparency log, hence the flag.)

## After install

```sh
sudo usermod -aG docker,libvirt "$USER"   # log out and back in
sudo usermod -s /usr/bin/fish "$USER"     # optional: fish as login shell
```

Membership of the `docker` group is equivalent to root access.

## Builds

[The workflow](.github/workflows/build.yml) runs daily and builds only when the
digest behind the base `latest` tag has changed. Pushes that change the build,
and manual runs, always build.

The base image is verified against Zirconium's key
([`verify/zirconium.pub`](verify/zirconium.pub)) before building. The result
gets the same tags as the base digest (`latest`, `latest.YYYYMMDD`, ...).

The repository secret `SIGNING_SECRET` holds the cosign private key matching
`signing.pub` (empty passphrase). Forks need their own key pair.
