#!/bin/bash
# config/update_assets.sh
# Fetch the latest release URLs using gh and save them to assets.env
set -e

OUT="config/assets.env"
TEMP_OUT=$(mktemp "$OUT.XXXXXX")
trap 'rm -f -- "$TEMP_OUT"' EXIT
echo "# Generated URLs" > "$TEMP_OUT"

get_url() {
    local repo=$1
    local pattern=$2
    local var=$3
    local assets url
    assets=$(gh release view --repo "$repo" --json assets --jq ".assets[].url")
    if ! url=$(grep -m 1 -P "$pattern" <<< "$assets"); then
        echo "No matching release asset for $var in $repo" >&2
        return 1
    fi
    echo "$var=\"$url\"" >> "$TEMP_OUT"
    echo "Fetched $var"
}

get_url "helix-editor/helix" "helix-.*-x86_64-linux.tar.xz" "HELIX_URL"
get_url "sxyazi/yazi" "yazi-x86_64-unknown-linux-musl.zip" "YAZI_URL"
get_url "ajeetdsouza/zoxide" "zoxide-.*-x86_64-unknown-linux-musl.tar.gz" "ZOXIDE_URL"
get_url "junegunn/fzf" "fzf-.*-linux_amd64.tar.gz" "FZF_URL"
get_url "BurntSushi/ripgrep" "ripgrep-.*-x86_64-unknown-linux-musl.tar.gz" "RIPGREP_URL"
get_url "starship/starship" "starship-x86_64-unknown-linux-musl.tar.gz" "STARSHIP_URL"
get_url "sharkdp/bat" "bat-.*-x86_64-unknown-linux-musl.tar.gz" "BAT_URL"
get_url "Wilfred/difftastic" '/difft(-[^/]+)?-x86_64-unknown-linux-gnu\.tar\.gz$' "DIFFT_URL"
get_url "dandavison/delta" '/delta-[^/]+-x86_64-unknown-linux-musl\.tar\.gz$' "DELTA_URL"
get_url "eza-community/eza" "eza_x86_64-unknown-linux-musl.tar.gz" "EZA_URL"
get_url "sharkdp/fd" "fd-.*-x86_64-unknown-linux-musl.tar.gz" "FD_URL"

TERRAFORM_VERSION=$(gh release view --repo hashicorp/terraform --json tagName -q '.tagName')
TERRAFORM_VERSION=${TERRAFORM_VERSION#v}
if [[ -z "$TERRAFORM_VERSION" ]]; then
    echo "No release tag found for Terraform" >&2
    exit 1
fi
echo "TERRAFORM_URL=\"https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip\"" >> "$TEMP_OUT"
echo "Fetched TERRAFORM_URL"

get_url "volta-cli/volta" '/volta-[^/]+-linux\.tar\.gz$' "VOLTA_URL"

mv -- "$TEMP_OUT" "$OUT"
