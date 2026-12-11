#!/bin/bash
##########################################################################
# VOID_KERNEL_HOOKS Uninstall script, by William Rueger (furryfixer)
# You must run with sudo or as root!
##########################################################################

if [ "$(id -u)" != "0" ]; then
   echo "Uninstall script must be run as root" 1>&2
   exit 1
fi
clear
echo "VOID_KERNEL_HOOKS Uninstall

This script will remove extra /etc/kernel.d/ hooks installed by
Void-Kernel-Hooks. If grub or efibootmgr hooks are missing, their
respective packages will be reinstalled. All other associated files
will be removed, including the two links in /boot. This could leave
the system unbootable, so if /boot/grub/grub.cfg exists, on exiting,
the script will invoke update-grub. The grub.cfg file overwritten
will be backed up to /boot/grub/grub-cfg-bk.

Do you wish to continue?

Press [Y/N] and <ENTER>."
read yn
[[ $yn != [Yy] ]] && exit 1
grub_state=$(xbps-query -p state grub)
efi_state=$(xbps-query -p state efibootmgr)
if [[ $grub_state = "installed" ]] && [[ ! -f /etc/kernel.d/post-install/50-grub ]]; then
	echo "
Reinstalling grub to restore grub hooks"
	xbps-install -yf grub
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
rm -vf /etc/kernel.d/post-install/30-update-links
rm -vf /etc/kernel.d/post-remove/30-repair-links
rm -vf /etc/kernel.d/pre-install/30-vkpurge
rm -vf /usr/local/bin/kernel-set-default
rm -vf /usr/bin/kernel-set-default
#
rm -vf /etc/kernel.d/post-install/30-vkpurge
rm -vf /etc/kernel.d/post-install/40-update-links
rm -vf /etc/kernel.d/post-remove/30-vkpurge
rm -vf /etc/kernel.d/post-remove/40-repair-links
rm -vf /etc/kernel.d/pre-install/20-rm_grub
rm -vf /etc/kernel.d/pre-remove/20-rm_grub
rm -vf /etc/krnl-series-default
rm -vf /usr/local/bin/krnl-series-set-dflt
rm -vf /usr/bin/krnl-series-set-dflt
rm -vf /etc/knrl-series-default
rm -vf /boot/vmlinuz-linux
rm -vf /boot/initramfs-linux.img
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
