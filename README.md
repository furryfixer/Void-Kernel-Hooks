# Void-Kernel-Hooks
Scripts specifically for Void Linux, to be placed in various /etc/kernel.d/ subdirectories and to link the most recently installed or upgraded kernel for a particular series or meta package to invariant names "vmlinuz-linux" and "initramfs-linux.img". This mimics the behavior of Arch linux for kernel upgrades. The default will link to the most recently installed/updated kernel for a chosen xbps package or meta-package, regardless of higher/lower version number. These scripts are provided under the GPL-3.0 license. **RE-INSTALL (meaning full git clone and running the updated "install.sh") IS REQUIRED when updating these files IF INSTALLED PRIOR TO 12/26/2026!**

## Recommended if any of the following apply
- A desire to link default to the most recently installed or updated kernel, not the highest version number
- A desire to purge older kernels automatically as updates occur
- A desire to install multiple kernel meta-packages or series at the same time, and automatically update them, but confine boot default to one series in particular
- A desire to avoid update-grub running every time a kernel updates (see below)

#### **Reorganized 12-2026! See CHANGELOG-12-2026 

## Installation
xbps, bash and procps-ng are required (base-system suffices). A modified version of vkpurge (vkh-purge) is included and is required. The hooks included here are designed to be placed in respective subdirectories of "/etc/kernel.d/", as noted by the comment near the top of each script. Use of the install script is strongly recommended over manually copying files. **Do NOT remove any pre-existing files in the /etc/kernel.d subdirectories because other essential kernel hooks not included here will be erased, and the system could become unbootable!**  To install, download all files in the repo, or:

git clone https://github.com/furryfixer/Void-Kernel-Hooks

Then from the download directory, run

```
chmod +x install.sh 
chmod +x uninstall.sh
sudo ./install.sh
```
Invoking update-grub or grub-mkconfig should generate a grub.cfg with the invariant kernel link names as defaults. The scripts assume the Arch conventions, creating default links as follows:

> linux	>     /boot/vmlinuz-linux  
> initrd  >    /boot/initramfs-linux.img

## Discussion:
After installing Void-Kernel-Hooks, the kernel link name, "vmlinuz-linux", will never change, but the target it links to in /boot will update instead. The invariant name makes the triggering of grub-mkconfig/update-grub optional with updates (see below). Default is assigned to the **most recently updated or installed kernel, regardless of version number**.

#### Confine default to one series with "krnl-series-set-dflt" ####

>A **"krnl-series-set-dflt"** script is provided, and must be run with root permissions to designate a default xbps kernel series. If "no series" is selected, the links will point to the kernel most recently installed/updated by xbps, regardless of package/series. In the context of the script, the "default" is NOT a specific kernel, but an xbps kernel series package or meta-package.  If designated, **this allows the default to upgrade only if the new kernel is within the desired series, such as: linux, linux-lts, linux-mainline, linux6.12 for example.**. Multiple xbps kernel packages can then be installed and updated at the same time, but the "vmlinuz-linux" link will always update within the default series. The script **will not install kernel packages, and will not list every available xbps kernel package in the repos, but only those that are locally installed**. You must use xbps-install to add a kernel package before it will be offered as a default choice by the script.

#### Preventing "grub-mkconfig" or "update-grub" from executing with kernel upgrades ####
>This is optional, and not recommended if kernels for different series will co-exist on the same /boot partition.
>There are three reasons to consider it:
>
- (1) Speed! Particularly if os-prober will need to examine many disks/partitions.  
- (2) A custom grub.cfg file has significant edits that we want to preserve.  
- (3) Grub boots using grub.cfg from a different partition/filesystem. If the current /boot/grub/grub.cfg exists but is not used, it is uselessly created/updated every time a kernel updates.  
>
>Disabling update-grub works best after first running it with GRUB_DISABLE_SUBMENU=y set in /etc/default/grub or by removing most advanced submenus from grub.cfg, leaving \"vmlinuz-linux\" and \"initramfs-linux.img\" as the only stanza for the default partition. This is because submenu entries will not update if kernels are updated or removed, and the advanced submenu will become outdated/inaccurate (but the default vmlinuz-linux link will always still be correct). If there are multiple kernel series, allowing update-grub is recommended to avoid manually editing a grub.cfg that is out-of-date for all but the default series. In either case, you still have the ability to run \"sudo update-grub\" at any time to update the boot menu. 

The install script will offer the option to disable automatic triggering of update-grub. The install script will also ask the user to set the initial default kernel series. If not using install.sh, run "krnl-series-set-dflt".

Two hooks are included which will delete obsolete kernels automatically when xbps-install, xbps-reconfigure, or xbps-remove operate on a kernel package. Because vkpurge removes the desired default links, a modified version called "vkh-purge" will be installed. While vkpurge will still be available if previously installed, **use of vkh-purge is suggested instead**, and **vkh-purge is required** for the new hooks themselves. As with vkpurge, the currently running kernel and the current version for any installed xbps linux kernel package will be preserved.

When the default is "no series" or no default is found, the hooks will link the boot default to any updating kernel, without regard to which series, meta-package, or version number. This is the previous behavior for these hooks. In that case, preference is still given to the most recent kernel installed or updated, **not the highest version number** among kernels in /boot. 

Changes made by the installer may be reversed by running "sudo ./uninstall.sh" from the download directory. 
