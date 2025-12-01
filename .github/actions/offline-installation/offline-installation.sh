#!/bin/bash
function check_package() {

    if [ "${sys_type}" == "deb" ]; then
        if ! apt list --installed 2>/dev/null | grep -q "${1}"; then
            echo "INFO: The package "${1}" is not installed."
            return 1
        fi
    elif [ "${sys_type}" == "rpm" ]; then
        if ! yum list installed 2>/dev/null | grep -q "${1}"; then
            echo "INFO: The package "${1}" is not installed."
            return 1
        fi
    fi
    return 0

}

function dashboard_installation() {

    install_package "som-dashboard"
    check_package "som-dashboard"

    echo "INFO: Generating certificates of the Som dashboard..."
    NODE_NAME=dashboard
    mkdir /etc/som-dashboard/certs
    mv -n som-certificates/$NODE_NAME.pem /etc/som-dashboard/certs/dashboard.pem
    mv -n som-certificates/$NODE_NAME-key.pem /etc/som-dashboard/certs/dashboard-key.pem
    cp som-certificates/root-ca.pem /etc/som-dashboard/certs/
    chmod 500 /etc/som-dashboard/certs
    chmod 400 /etc/som-dashboard/certs/*
    chown -R som-dashboard:som-dashboard /etc/som-dashboard/certs

    if [ "${sys_type}" == "deb" ]; then
        enable_start_service "som-dashboard"
    elif [ "${sys_type}" == "rpm" ]; then
        /usr/share/som-dashboard/bin/opensearch-dashboards "-c /etc/som-dashboard/opensearch_dashboards.yml" --allow-root > /dev/null 2>&1 &
    fi

    retries=0
    # In this context, 302 HTTP code refers to SSL certificates warning: success.
    until [ "$(curl -k -s -I -w "%{http_code}" https://127.0.0.1 -o /dev/null --fail)" -ne "302" ] || [ "${retries}" -eq 5 ]; do
        echo "INFO: Sleeping 10 seconds."
        sleep 10
        retries=$((retries+1))
    done
    if [ ${retries} -eq 5 ]; then
        echo "ERROR: The Som dashboard installation has failed."
        exit 1
    else
        echo "INFO: The Som dashboard is ready."
    fi

}

function enable_start_service() {

    systemctl daemon-reload
    systemctl enable "${1}"
    systemctl start "${1}"

    retries=0
    until [ "$(systemctl status "${1}" | grep "active")" ] || [ "${retries}" -eq 3 ]; do
        sleep 2
        retries=$((retries+1))
        systemctl start "${1}"
    done

    if [ ${retries} -eq 3 ]; then
        echo "ERROR: The "${1}" service could not be started."
        exit 1
    fi

}

function filebeat_installation() {

    install_package "filebeat"
    check_package "filebeat"

    cp ./som-offline/som-files/filebeat.yml /etc/filebeat/ &&\
    cp ./som-offline/som-files/som-template.json /etc/filebeat/ &&\
    chmod go+r /etc/filebeat/som-template.json

    sed -i 's|\("index.number_of_shards": \)".*"|\1 "1"|' /etc/filebeat/som-template.json
    filebeat keystore create
    echo admin | filebeat keystore add username --stdin --force
    echo admin | filebeat keystore add password --stdin --force
    tar -xzf ./som-offline/som-files/som-filebeat-0.4.tar.gz -C /usr/share/filebeat/module

    echo "INFO: Generating certificates of Filebeat..."
    NODE_NAME=som-1
    mkdir /etc/filebeat/certs
    mv -n som-certificates/$NODE_NAME.pem /etc/filebeat/certs/filebeat.pem
    mv -n som-certificates/$NODE_NAME-key.pem /etc/filebeat/certs/filebeat-key.pem
    cp som-certificates/root-ca.pem /etc/filebeat/certs/
    chmod 500 /etc/filebeat/certs
    chmod 400 /etc/filebeat/certs/*
    chown -R root:root /etc/filebeat/certs

    if [ "${sys_type}" == "deb" ]; then
        enable_start_service "filebeat"
    elif [ "${sys_type}" == "rpm" ]; then
        /usr/share/filebeat/bin/filebeat --environment systemd -c /etc/filebeat/filebeat.yml --path.home /usr/share/filebeat --path.config /etc/filebeat --path.data /var/lib/filebeat --path.logs /var/log/filebeat &
    fi

    sleep 30
    eval "filebeat test output"
    if [ "${PIPESTATUS[0]}" != 0 ]; then
        echo "ERROR: The Filebeat installation has failed."
        exit 1
    fi

}

function indexer_initialize() {
    /usr/share/som-indexer/bin/indexer-security-init.sh

    retries=0
    while ! grep -E "\[node-[0-9]+\] Node 'node-[0-9]+' initialized" /var/log/som-indexer/som-cluster.log && [ "${retries}" -lt 5 ]; do
        sleep 5
        retries=$((retries+1))
    done

    if [ ${retries} -eq 5 ]; then
        echo "ERROR: The indexer node is not started."
        exit 1
    fi

}

function indexer_installation() {

    if [ "${sys_type}" == "rpm" ]; then
        rpm --import ./som-offline/som-files/GPG-KEY-SOM
    fi

    install_package "som-indexer"
    check_package "som-indexer"

    echo "INFO: Generating certificates of the Som indexer..."
    NODE_NAME=node-1
    mkdir /etc/som-indexer/certs
    mv -n som-certificates/$NODE_NAME.pem /etc/som-indexer/certs/indexer.pem
    mv -n som-certificates/$NODE_NAME-key.pem /etc/som-indexer/certs/indexer-key.pem
    mv som-certificates/admin-key.pem /etc/som-indexer/certs/
    mv som-certificates/admin.pem /etc/som-indexer/certs/
    cp som-certificates/root-ca.pem /etc/som-indexer/certs/
    chmod 500 /etc/som-indexer/certs
    chmod 400 /etc/som-indexer/certs/*
    chown -R som-indexer:som-indexer /etc/som-indexer/certs

    sed -i 's|\(network.host: \)"0.0.0.0"|\1"127.0.0.1"|' /etc/som-indexer/opensearch.yml

    if [ "${sys_type}" == "rpm" ]; then
        runuser "som-indexer" --shell="/bin/bash" --command="OPENSEARCH_PATH_CONF=/etc/som-indexer /usr/share/som-indexer/bin/opensearch" > /dev/null 2>&1 &
        sleep 20
    elif [ "${sys_type}" == "deb" ]; then
        enable_start_service "som-indexer"
    fi

    indexer_initialize
    sleep 10
    eval "curl -s -XGET https://127.0.0.1:9200 -u admin:admin -k --fail"
    if [ "${PIPESTATUS[0]}" != 0 ]; then
        echo "ERROR: The Som indexer installation has failed."
        exit 1
    fi

}

function install_package() {

    if [ "${sys_type}" == "deb" ]; then
        dpkg -i ./som-offline/som-packages/"${1}"*.deb
    elif [ "${sys_type}" == "rpm" ]; then
        rpm -ivh ./som-offline/som-packages/"${1}"*.rpm
    fi

}

function manager_installation() {

    install_package "som-manager"
    check_package "som-manager"

    if [ "${sys_type}" == "deb" ]; then
        enable_start_service "som-manager"
    elif [ "${sys_type}" == "rpm" ]; then
        /var/ossec/bin/som-control start
    fi

}

export sys_type="$1"

indexer_installation
echo "INFO: Som indexer installation completed."

manager_installation
echo "INFO: Som manager installation completed."

filebeat_installation
echo "INFO: Filebeat installation completed."

dashboard_installation
echo "INFO: Som dashboard installation completed."
