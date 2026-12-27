#!/bin/bash
#################################################################
# VOID-KERNEL-HOOKS install script, by William Rueger (furryfixer)
# Offered under GPL-3.0 license 
#################################################################
clear
echo "VOID-KERNEL-HOOKS Install

Designed for Void Linux only! Links with standard names will be
created in \boot for the current kernel in a chosen xbps package.
The unchanging names for the links will be \"vmlinuz-linux\" and
\"initramfs-linux.img\". Running of update-grub or grub-mkconfig
will become optional with kernel updates. Problems are rare, but
could make your system unbootable. Use at your own risk! If 
\"no series\" is selected, the default link will always be to the
most recently updated kernel. If a specific series is selected,
the boot default link will only change to updates within that
series, whether multiple xbps kernel series are installed or not.
Example defaults include:
(linux|linux-lts|linux-mainline|linux6.12).
To undo all changes, run the provided \"uninstall.sh\" script.

Do you wish to continue?
Press [y/n] and <ENTER>."
read yn
[[ $yn != [Yy] ]] && exit 1
#----
remove_files () {
	rmfile=$1
	[[ -f $rmfile ]] && rm -v $rmfile
}

hook_install () { # $1 is filename, #2 is target "/dir/" with trailing slash 
	cp -v $1 $2
	chmod 0750 ${2}${1}
}

#----
# user must be root
if [ "$(id -u)" != "0" ]; then
   echo "Installation must be run as root. Exiting"
   exit 1
fi
if ! ls -A /boot >/dev/null 2>&1 ; then
	echo "/boot directory is not mounted or is empty.
Exiting..."
	exit 1
fi
if [[ ! -d /etc/kernel.d/post-install ]] || [[ ! -d /etc/kernel.d/post-remove ]] \
	|| [[ ! -d /etc/kernel.d/pre-install ]] || [[ ! -d /etc/kernel.d/pre-remove ]]; then
	echo "Required /etc/kernel.d hook directories are missing. Is this Void Linux?

Exiting...
"
	exit 1
fi
echo "-------------------------------------------------------

Prevent \"grub-mkconfig\" or \"update-grub\" auto execution?

See README.md or Github repo Readme for details. Automatic
running of update-grub/grub-mkconfig after kernel updates can
be disabled. Even when disabled, you retain the ability to run
\"sudo update-grub\" at any time. This option is recommended
for speed, to preserve custom edits to /boot/grub/grub.cfg,
or if the /boot/grub/grub.cfg on this filesystem is NOT the
default one used by grub. This option is NOT recommended if
multiple xbps kernel series packages will co-exist on this
same /boot filesystem. If approved, the pre-existing
\"50-grub\" hook will not execute. \"50-efibootmgr\" will
not be altered, and will run if elsewhere set to do so.

Given this information, Disable automatic update-grub?
Press [y/n] and <ENTER>."
read yn				
if [[ $yn = [Yy] ]]; then
	grub_on=false
	echo "
update-grub will NOT run automatically with kernel updates

Press <Enter> to continue..."
	read a
else
	grub_on=true
	echo "
update-grub will continue to run with kernel updates.

Press <Enter> to continue..."
	read a
fi
echo "40-inst-kpurge
40-rm-kpurge
49-update-links
49-repair-links
krnl-series-set-dflt
vkh-purge" > /tmp/vkh-src
while IFS= read -r fname; do
	if [[ ! -f "$fname" ]]; then
		echo "install.sh must be run from within directory containing the git clone
or a download directory with all new hooks and the \"krnl-series-set-dflt\" file present.
One or more required files not found in $(pwd).
  
Exiting...
"
		exit 1
	fi
done < "/tmp/vkh-src"
rm -f /tmp/vkh-src
# Remove renamed files from previous versions if present
remove_files /etc/kernel.d/pre-install/20-rm_grub
remove_files /etc/kernel.d/pre-remove/20-rm_grub
remove_files /etc/kernel.d/post-install/30-update-links
remove_files /etc/kernel.d/post-remove/30-repair-links
remove_files /etc/kernel.d/pre-install/30-vkpurge
remove_files /etc/kernel.d/post-install/30-vkpurge
remove_files /etc/kernel.d/post-remove/30-vkpurge
remove_files /etc/krnl-series-default

# Reinstall grub and efibootmgr if missing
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

Installing Void kernel hooks...
"
hook_install 40-inst-kpurge  /etc/kernel.d/post-install/
hook_install 40-rm-kpurge  /etc/kernel.d/post-remove/
hook_install 49-update-links  /etc/kernel.d/post-install/
hook_install 49-repair-links /etc/kernel.d/post-remove/
echo "# /etc/vkh.conf, part of Void-Kernel-Hooks
# This file automatically generated. DO NOT EDIT.
#" > /etc/vkh.conf
if [[ $grub_on = false ]]; then
	echo "GRUB_ON=false" >> /etc/vkh.conf
else
	echo "GRUB_ON=true" >> /etc/vkh.conf
fi	
## Check PATH
if grep -q "/usr/local/bin" <<< $PATH; then
	prefix="/usr/local/bin"
	mkdir -p /usr/local/bin
else
	prefix="/usr/bin"
fi
remove_files ${prefix}/kernel-set-default # previous name
cp -v krnl-series-set-dflt ${prefix}/krnl-series-set-dflt
chmod 0755 ${prefix}/krnl-series-set-dflt
cp -v vkh-purge ${prefix}/vkh-purge
chmod 0755 ${prefix}/vkh-purge
echo "
------------------------------------------------------
If no errors, hooks were successfully installed, but a
first-run version of \"krnl-series-set-dflt\" is needed
to activate them, and follows below.
------------------------------------------------------
"
echo "
You will now be asked which kernel package series is to be used
as the boot default for grub on this partition. The default will
follow updates to the relevant xbps kernel package. The default may
be a meta-package (linux|linux-lts|linux-mainline) or a specific
series (e.g linux6.18). Designating a default series prevents being
led astray by updates to non-default packages, for which xbps may
provide more recent kernel updates than for the default series.
If \"no series\" is chosen, the default will link to the kernel
most recently installed or updated by xbps, regardless of
package/series or version number.

Press <Enter> to continue..."
read a
if ! ls -A /boot >/dev/null 2>&1 ; then
	echo "/boot directory is not mounted or is empty.
Exiting..."
	exit 1
fi
rm -f /tmp/kern-series
if xbps-query -l | grep -q 'kernel meta' ; then ##  Test for null to prevent error msg next
	xbps-query -l | grep 'kernel meta' | awk '{ print $2 }' | xargs xbps-uhelper getpkgname > /tmp/kern-series
	sed -i 's/$/ meta-package/' /tmp/kern-series
fi
if xbps-query -l | grep 'linux' | grep 'series)' | grep -vq 'headers' ; then ## Test for null output
	xbps-query -l | grep 'linux' | grep 'series)' | grep -v 'headers' | awk '{ print $2 }' | xargs xbps-uhelper getpkgname >> /tmp/kern-series
fi
echo "no series (default = kernel updated last by xbps)" >> /tmp/kern-series
clear
echo "
If a desired kernel package does not appear in this local list, choose
an alternative or \"no series\" for now, and after this installer completes,
xbps-install the missing kernel package or metapackage. After that,
separately run \"krnl-series-set-dflt\" from the command line.
"
i=1
while IFS= read -r kseries; do
	echo "(${i}) "$kseries
	((i++))
done < "/tmp/kern-series"
echo "
From the above list, enter the number from the first column for
the kernel series that you would like boot default to track,
followed by <Enter> key
"
read num
kdef_verbose=$(cat /tmp/kern-series | head -n $num | tail -n1)
[[ $kdef_verbose = "" ]] && kdef_verbose="no series (default = kernel updated last by xbps)"
echo "
The default series will be

\"$kdef_verbose\"

Is this correct? Press [y/n] <Enter>"
read yn
echo "---------------------------------"
if [[ $yn = [Yy] ]]; then
	if grep -q 'no series' <<< $kdef_verbose ; then # no default
		echo "DEFAULT_SERIES=\"no series\"" >> /etc/vkh.conf
		kdefault=""
	else
		echo "DEFAULT_SERIES=\"${kdef_verbose}\"" >> /etc/vkh.conf
		kdefault=$(cut -d' ' -f1 <<< $kdef_verbose)	
		if grep -q -- 'meta-package' <<< $kdef_verbose ; then
			pkgname=$(xbps-query -x $kdefault | head -n1 | cut -d'>' -f1)
		else
			pkgname=$kdefault	
		fi
		pkgver=$(xbps-query -p pkgver $pkgname | cut -d'-' -f2-)
		INITRAMFS="initramfs-${pkgver}.img"
		VMLINUZ="vmlinuz-${pkgver}"
		[ ! -e "/boot/$VMLINUZ" ] && VMLINUZ="vmlinux-${pkgver}" # In case future "vmlinux" series
		if [ ! -e "/boot/${INITRAMFS}" ] || [ ! -e "/boot/${VMLINUZ}" ]; then
			echo "
Matching kernel version or initramfs in /boot does not
exist for $pkgname. Package may need updated or is broken.
Please remove, reconfigure or re-install the xbps package.
Default series will reset to \"no series\", and links
will be to the bootable kernel most recently installed.
Run \"krnl-series-set-dflt\" to change.

Press <Enter> to continue..."
			read yn
			kdefault=""
			sed -i "s/${kdef_verbose}/no series/" /etc/vkh.conf
		else 
			clear
			echo "Setting default links:
"
			ln -svf /boot/$INITRAMFS /boot/initramfs-linux.img
			ln -svf /boot/$VMLINUZ /boot/vmlinuz-linux
			echo "
The \"vmlinuz-linux\" default now linked to the current kernel for
--  $kdef_verbose  --"
		fi
	fi
	rm -f /tmp/kern-series
else
	echo "
A DEFAULT WAS NOT SET! If only updating one kernel at a time, and no 
meta-package, this is fine. The default will always link the most recent 
kernel installed. Otherwise, consider running \"krnl-series-set-dflt\" 
separately after this script exits.
	
Press <Enter>..."
	read a
fi
if [[ $kdefault = "" ]]; then
	clear
	echo "Linking default to latest kernel in /boot
" 
	# vmlinuz ctime is not updated on reinstalled kernels, but initramfs ctime is!
	# Use ctime of initramfs to determine most recently installed/reinstalled
	ls -c /boot/initramfs* 2>/dev/null | grep -v '\-linux' |  cut -d'-' -f2- | sed 's/.\{4\}$//' > /tmp/initfs
	while IFS= read -r initver; do
		VM_FROM_INIT=$(ls /boot/vmlinu[xz]-${initver} 2>/dev/null | head -n1)
		if [[ -e $VM_FROM_INIT ]]; then
			ln -svf /boot/initramfs-${initver}.img /boot/initramfs-linux.img 
			ln -svf $VM_FROM_INIT /boot/vmlinuz-linux
			break
		fi
	done < /tmp/initfs
	rm -f /tmp/initfs
fi
## End krnl-series-set-dflt first run
echo "
If no errors, Void-Kernel-Hooks installation succeeded.

If grub boots from a config file on a partition other than
this one, you will need to manually run sudo update-grub once
from the other partition, or edit the relevant grub.cfg file on
that partition to add the new link names \"vmlinuz-linux\" and
\"initramfs-linux.img\" for the current root partition.

Press <Enter> to continue
-----------------------------"
read a
if [[ ! -f "/boot/grub/grub.cfg" ]]; then
	run_grub_update=false  # Do not update if does not exist already
	echo "No /boot/grub/grub.cfg is found on this filesystem,
Run update-grub manually after this script exits if you need to
create it (not necessary if grub uses a config file on another
partition)."
else # grub.cfg exists
	run_grub_update=true
	if [[ $grub_on = false ]]; then
		stanza_found=false 
		if  grep -Fq "initramfs-linux.img" /boot/grub/grub.cfg ; then
			ROOT_DEV=$(findmnt -no SOURCE /)
			ROOT_UUID=$(findmnt -no UUID /)
			root_vmlinux=$(grep "$ROOT_DEV" /boot/grub/grub.cfg | grep -F "vmlinuz-linux")
			if [[ -z "$root_vmlinux" ]]; then
				 root_vmlinux=$(grep "$ROOT_UUID" /boot/grub/grub.cfg | grep -F "vmlinuz-linux")
			fi
			[[ -n "$root_vmlinux" ]] &&	stanza_found=true
		fi
		if "$stanza_found"; then
			run_grub_update=false
			echo "
A stanza with \"vmlinuz-linux\" was found for this root partition 
in /boot/grub/grub.cfg"
		else
			echo "
The required stanza with \"vmlinuz-linux\" and \"initramfs-linux.img\"
is not detected in \"/boot/grub/grub.cfg\" for this root partition.
update-grub will be forced to run once to create it. This will overwrite
any customizations previously made to this file. A backup of the current
file will be made and named \"/boot/grub/grub-cfg-bk\"."
			cp /boot/grub/grub.cfg /boot/grub/grub-cfg-bk
		fi
	fi
fi
if [[ $run_grub_update = true ]]; then
	echo "
update-grub will run following this script"
else
	echo "
update-grub will NOT run immediately after this script"
fi
echo "
A script is provided in the git repository to uninstall
Void-kernel-hooks. Run as root or sudo \"uninstall.sh\".

Press <Enter> to continue"
read a
	echo "Exiting...
"
[[ $run_grub_update = true ]] && exec update-grub
exit
