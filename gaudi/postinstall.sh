#!/bin/bash

# Check if the user has root access
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root by issuing 'sudo $0'"
    exit
fi


## Install keys for admindais
function keys () {
	LINK_KEYS=http://${SOME_HOST}/keys.tgz

	echo "TARGET_DIR is $TARGET_DIR"
	curl -k $LINK_KEYS -o /tmp/keys.tgz
	mkdir -p ${TARGET_DIR}/.ssh
	tar zxvf /tmp/keys.tgz -C ${TARGET_DIR}/.ssh

	## Take ownership of keys
	chown ${SUDO_UID}:${SUDO_GID} ${TARGET_DIR}/.ssh/ -R
	chmod 0700 ${TARGET_DIR}/.ssh
	chmod 0600 ${TARGET_DIR}/.ssh/*
}

function runtimes() {

	## Install container runtimes
	SCRIPT_NAME=install-container-runtimes.sh
	[ -x $SCRIPT_NAME ] && $SCRIPT_NAME
}

function certs() {

	## Install container runtimes
	SCRIPT_NAME=ca-certs.sh
	[ -x $SCRIPT_NAME ] && $SCRIPT_NAME
}

function repos() {
	## Copy repo sources for other
	echo "TODO"
}

function cleanup () {
	## apt cleanup
	## TODO : Run only on ub26
	if grep -q "resolute" /etc/os-release; then 
		apt -y modernize-sources
		rm -f /etc/apt/sources.list.d/*.bak
	fi

	## Disable unneeded services to speed up system
	systemctl mask apt-news.service
	systemctl mask esm-cache.service

	apt -y autoremove
	apt -y clean

	## TODO: Remove hostname only if dhcp hostname exists
	## Remove hostname
	rm -f /etc/hostname
	## OR set if DDI entry is not present
	# hostnamectl set-hostname $SOME_NAME
	journalctl --vacuum-time=1s
	history -c

	## Others
	[ -f /root/basesetup.sh ] && rm -f /root/basesetup.sh
	[ -f /root/nfs-setup.sh ] && rm -f /root/nfs-setup.sh

}

if [ $# -lt 1 ]; then
	keys
	certs
	runtimes
	cleanup
else
	$1
fi
