#!/usr/bin/env bash
set -eo pipefail

token=${GH_SETUP_GITHUB_TOKEN}
if [ -z "${token}" ]; then
  token=${GITHUB_TOKEN}
fi
repo="step-security/gh-setup"
tag=${GH_SETUP_GH_SETUP_VERSION}
if [ -z "${tag}" ]; then
    tag="$(curl -sSL --fail --retry 3 -H "Accept: application/vnd.github+json" -H "Authorization: Bearer ${token}" https://api.github.com/repos/${repo}/releases/latest | grep tag_name | awk -F':' '{print $2}' | awk -F'\"' '{print $2}' || true)"
fi
if [[ "${tag}" == "latest" ]]; then
    tag="$(curl -sSL --fail --retry 3 -H "Accept: application/vnd.github+json" -H "Authorization: Bearer ${token}" https://api.github.com/repos/${repo}/releases/latest | grep tag_name | awk -F':' '{print $2}' | awk -F'\"' '{print $2}' || true)"
fi
if [ -z "${tag}" ]; then
    echo "failed to resolve the version of gh-setup" >&2
    exit 1
fi
arch="$(uname -m)"

if uname -a | grep Msys > /dev/null; then
  if [ $arch = "x86_64" ]; then
    exe="gh-setup_${tag}_windows_amd64.exe"
  fi
  bin="${TEMP}/gh-setup"
elif uname -a | grep Darwin > /dev/null; then
  if [ $arch = "x86_64" ]; then
    exe="gh-setup_${tag}_darwin_amd64"
  elif [ $arch = "arm64" ]; then
    exe="gh-setup_${tag}_darwin_arm64"
  fi
  bin="${TMPDIR}gh-setup"
elif uname -a | grep Linux > /dev/null; then
  if [ $arch = "x86_64" ]; then
      exe="gh-setup_${tag}_linux_amd64"
  elif [ $arch = "arm64" ] || [ $arch = "aarch64" ]; then
      exe="gh-setup_${tag}_linux_arm64"
  fi
  bin="/tmp/gh-setup"

  # If on a container or a self-hosted runner, install curl
  if !(type "curl" > /dev/null 2>&1); then
    if (type "apt-get" > /dev/null 2>&1); then
      apt-get update || true
      apt-get -y install curl || true
    elif (type "yum" > /dev/null 2>&1); then
      yum install -y curl || true
    elif (type "apk" > /dev/null 2>&1); then
      apk add --no-cache curl || true
    fi
  fi
fi

# download
<<<<<<< 243bd53bc782ada6d2ae4bf096786f076d519795
curl -sL -o ${bin} https://github.com/step-security/gh-setup/releases/download/${tag}/${exe}
chmod +x ${bin}
${bin} version
=======
curl -sSL --fail --retry 3 -o "${bin}" "https://github.com/k1LoW/gh-setup/releases/download/${tag}/${exe}"
chmod +x "${bin}"
"${bin}" version
>>>>>>> 8d35098a6d24d24f99959f27ce0fb71924cdc8f7
echo "bin=${bin}" >> ${GITHUB_OUTPUT}
