#!/bin/bash
# Runs inside the image build; expects IMAGE_REPO and /tmp/signing.pub.
set -euxo pipefail

dnf -y install \
    jq \
    fish \
    moby-engine docker-cli docker-buildx docker-compose \
    libvirt virt-install virt-manager virt-viewer \
    qemu-kvm swtpm edk2-ovmf

systemctl enable \
    docker.service \
    virtqemud.service virtqemud.socket \
    virtnetworkd.socket virtstoraged.socket virtnodedevd.socket \
    virtnwfilterd.socket virtsecretd.socket virtinterfaced.socket \
    virtproxyd.socket

# Docker otherwise sets the FORWARD policy to DROP, which cuts off libvirt guests.
mkdir -p /etc/docker
echo '{ "ip-forward-no-drop": true }' > /etc/docker/daemon.json

# Trust our signing key for this repository, keeping the base image's policy.
name="${IMAGE_REPO#*/}"
name="${name//\//-}"
key="/usr/share/pki/containers/${name}.pub"
install -Dm0644 /tmp/signing.pub "$key"

policy=/etc/containers/policy.json
[ -e "$policy" ] || policy=/usr/share/containers/policy.json
jq --arg repo "$IMAGE_REPO" --arg key "$key" \
    '.transports.docker[$repo] = [{
        type: "sigstoreSigned",
        keyPath: $key,
        signedIdentity: { type: "matchRepository" }
    }]' "$policy" > /tmp/policy.json
cat /tmp/policy.json > "$policy"

mkdir -p /usr/share/containers/registries.d
printf 'docker:\n  %s:\n    use-sigstore-attachments: true\n' "$IMAGE_REPO" \
    > "/usr/share/containers/registries.d/${name}.yaml"

rm -rf /tmp/signing.pub /tmp/build.sh /tmp/policy.json /var/lib/dnf
