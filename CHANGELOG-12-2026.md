**REINSTALL IS REQUIRED AFTER 12/26/2026 Updates!**

Major changes were made to the Void-Kernel_Hooks (VKH) Repo in 12/2026.

The philosophy, recommendations for use, and caveats for these hooks was reorganized in README.md.

The repo was restructured to contain a simple collection of files without the directory tree. This discourages installing the scripts manually without the install.sh script, and lessens the chance of overwriting /etc/kernel.d subdirectories accidently.

The basic functionality of VKH hooks is unchanged, but some files have been added, altered, removed or renamed. This was done to lessen confusion and increase efficiency. Numbers in the names were reassigned to better fit lexical ordering conventions. 30-repair-links and 30-update-links were changed to 49-repair-links and 49-update-links respectively. The "kernel-set-default" script was renamed to "krnl-series-set-dflt" to lessen confusion over the meaning of "default". 

Due to limitations imposed by the vkpurge command, a modified version was created, called "vkh-purge". The 30-vkpurge hook is replaced by by two new hooks, post-remove/40-rm-kpurge, and post-install/40-inst-kpurge, to take advantage of the new vkh-purge command. This allows more frequent reaping of obsolete kernels in /boot, while preserving the default links.

The 20-rm_grub hook was removed. If the installer choice is to disable automatic update-grub, The 50-grub hook will not be deleted, but will instead just lose execute permissions. 50-efibootmgr will also remain and continue to run (although it does nothing by default if grub in use).

The "install.sh" script was substantially rewritten, including the addition of a check to ensure that if /boot/grub/grub.cfg exists, it contains a stanza with vmlinuz-linux associated with the root directory in use. If not, update-grub is forced one time to include it, even if the installer chooses not to update-grub automatically going forward. A backup of the original grub.cfg will be saved.

The "uninstall.sh" script was rewritten to force update-grub if /boot/grub/grub.cfg exists, and save a backup of the overwritten grub.cfg.

A bug which sometimes prevented 30-update-links from updating to the most recent kernel if no default series existed was corrected.

"krnl-series-set-dflt" now displays the current default before offering the change menu.

Minor bug-fixes, mostly for rare edge cases like manually removing files in /boot.

Do NOT mix older file versions with newer ones from this repo. In particular, do not try to use the new version of "install.sh" with the old version of the repo, or the old "install.sh" with the updated version of the repo. 
