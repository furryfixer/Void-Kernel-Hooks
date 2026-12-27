#!/bin/bash
####################################################################
# VOID_KERNEL_HOOKS Uninstall script, by William Rueger (furryfixer)
# You must run with sudo or as root!
####################################################################
clear
echo "VOID_KERNEL_HOOKS Uninstall

This script will remove extra /etc/kernel.d/ hooks installed
by Void-Kernel-Hooks. If the update-grub (50-grub) hooks were
disabled, they will be re-enabled. All other associated files
will be removed, including the two links in /boot. This could
leave the system unbootable, so if /boot/grub/grub.cfg exists,
on exiting, the script will invoke update-grub. The grub.cfg
file overwritten will be backed up to /boot/grub/grub-cfg-bk.

Do you wish to continue?

Press [y/n] and <ENTER>."
read yn
[[ $yn != [Yy] ]] && exit 1
#---
remove_files () {
	rmfile=$1
	[[ -f $rmfile ]] && rm -v $rmfile
}
#---
if [ "$(id -u)" != "0" ]; then
   echo "Uninstall script must be run as root" 1>&2
   exit 1
fi
grub_state=$(xbps-query -p state grub)
efi_state=$(xbps-query -p state efibootmgr)
if [[ $grub_state = "installed" ]]; then
	if [[ ! -f /etc/kernel.d/post-install/50-grub ]]; then
		echo "
Reinstalling grub to restore grub hooks"
		xbps-install -yf grub
	fi
	chmod 0750 /etc/kernel.d/post-install/50-grub
	chmod 0750 /etc/kernel.d/post-remove/50-grub
fi
if [[ $efi_state = "installed" ]] && [[ ! -f /etc/kernel.d/post-install/50-efibootmgr ]]; then
		echo "
Reinstalling efibootmgr to restore efibootmgr hooks"
		xbps-install -yf efibootmgr
fi	
echo "
Uninstalling Void-Kernel-Hooks...
"
# Remove renamed files from previous versions if present
remove_files /etc/kernel.d/pre-install/20-rm_grub
remove_files /etc/kernel.d/pre-remove/20-rm_grub
remove_files /etc/kernel.d/post-install/30-update-links
remove_files /etc/kernel.d/post-remove/30-repair-links
remove_files /etc/kernel.d/pre-install/30-vkpurge
remove_files /etc/kernel.d/post-install/30-vkpurge
remove_files /etc/kernel.d/post-remove/30-vkpurge
remove_files /etc/krnl-series-default
remove_files /usr/local/bin/kernel-set-default
remove_files /usr/bin/kernel-set-default
#
remove_files /etc/kernel.d/post-install/40-inst-kpurge
remove_files /etc/kernel.d/post-install/49-update-links
remove_files /etc/kernel.d/post-remove/40-rm-kpurge
remove_files /etc/kernel.d/post-remove/49-repair-links
remove_files /etc/vkh.conf
remove_files /usr/local/bin/krnl-series-set-dflt
remove_files /usr/bin/krnl-series-set-dflt
remove_files /usr/local/bin/vkh-purge
remove_files /usr/bin/vkh-purge
remove_files /boot/vmlinuz-linux
remove_files /boot/initramfs-linux.img

echo "
Files installed by Void-Kernel-Hooks successfully removed.

Press <Enter> to finish and exit"
read a
echo "Exiting...
"
if [[ -f /boot/grub/grub.cfg ]]; then
	cp -v /boot/grub/grub.cfg /boot/grub/grub-cfg-bk	
	exec update-grub
fi
exit
