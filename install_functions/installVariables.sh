# Som installer - variables
# Copyright (C) 2015, Som Inc.
#
# This program is a free software; you can redistribute it
# and/or modify it under the terms of the GNU General Public
# License (version 2) as published by the FSF - Free Software
# Foundation.

## Package vars
readonly som_major="5.0"
readonly som_version="5.0.0"
readonly filebeat_version="7.10.2-*"
readonly som_install_vesion="0.1"
source_branch="v${som_version}"
last_stage=""

repogpg="https://packages.som.com/key/GPG-KEY-SOM"
repobaseurl="https://packages.som.com/5.x"
reporelease="stable"
filebeat_som_module="${repobaseurl}/filebeat/som-filebeat-0.4.tar.gz"
bucket="packages.som.com"
repository="5.x"

## Links and paths to resources
readonly resources="https://${bucket}/${som_major}"
readonly base_url="https://${bucket}/${repository}"
base_path="$(dirname "$(readlink -f "$0")")"
readonly base_path
config_file="${base_path}/config.yml"
readonly tar_file_name="som-install-files.tar"
tar_file="${base_path}/${tar_file_name}"

filebeat_som_template="https://raw.githubusercontent.com/som/som/${source_branch}/extensions/elasticsearch/7.x/som-template.json"

readonly dashboard_cert_path="/etc/som-dashboard/certs"
readonly filebeat_cert_path="/etc/filebeat/certs"
readonly indexer_cert_path="/etc/som-indexer/certs"

readonly logfile="/var/log/som-install.log"
debug=">> ${logfile} 2>&1"
readonly yum_lockfile="/var/run/yum.pid"
readonly apt_lockfile="/var/lib/dpkg/lock"

## Offline Installation vars
readonly base_dest_folder="som-offline"
manager_deb_base_url="${base_url}/apt/pool/main/w/som-manager"
filebeat_deb_base_url="${base_url}/apt/pool/main/f/filebeat"

indexer_deb_base_url="${base_url}/apt/pool/main/w/som-indexer"
dashboard_deb_base_url="${base_url}/apt/pool/main/w/som-dashboard"
manager_rpm_base_url="${base_url}/yum"
filebeat_rpm_base_url="${base_url}/yum"

indexer_rpm_base_url="${base_url}/yum"
dashboard_rpm_base_url="${base_url}/yum"
readonly som_gpg_key="https://${bucket}/key/GPG-KEY-SOM"
filebeat_config_file="${resources}/tpl/som/filebeat/filebeat.yml"
readonly offline_filebeat_version="7.10.2"

adminUser="som"
adminPassword="som"

http_port=443
som_aio_ports=( 9200 9300 1514 1515 1516 55000 "${http_port}")
readonly som_indexer_ports=( 9200 9300 )
readonly som_manager_ports=( 1514 1515 1516 55000 )
som_dashboard_port="${http_port}"
# `lsof` and `openssl` are installed separately
wia_yum_dependencies=( systemd grep tar coreutils sed procps-ng gawk curl )
readonly wia_apt_dependencies=( systemd grep tar coreutils sed procps gawk curl )
readonly som_yum_dependencies=( libcap )
readonly som_apt_dependencies=( apt-transport-https libcap2-bin gnupg )
readonly indexer_yum_dependencies=( coreutils )
readonly indexer_apt_dependencies=( debconf adduser procps gnupg apt-transport-https )
readonly dashboard_yum_dependencies=( libcap )
readonly dashboard_apt_dependencies=( debhelper tar curl libcap2-bin gnupg apt-transport-https )
readonly wia_offline_dependencies=( curl tar gnupg openssl lsof )
wia_dependencies_installed=()
