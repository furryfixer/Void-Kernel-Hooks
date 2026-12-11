The hooks themselves and their functionality are essentially unchanged.

The repo was restructured to contain a simple collection of files without the directory tree. This discourages installing the scripts manually without the install.sh script, and lessens the chance of overwriting /etc/kernel.d subdirectories accidently.

The desination of 30-vkpurge was changed from ../pre-install to both ../post-install and ../post-remove subdirectories, to allow more efficient purging of obsolete kernels. To avoid confusion in the ordering, names of 30-repair-links and 30-update-links were changed to 40-repair-links and 40-update-links respectively. "kernel-set-default" was renamed to "krnl-series-set-dflt" to lessen confusion over meaining of "default".

The philosophy, recommendations for use, and caveats for these hooks was reorganized in README.md,

The "install.sh" script was substantially rewritten, including the addition of a check to ensure that if /boot/grub/grub.cfg exists, it contains a stanza with vmlinuz-linux associated with the root directory in use. If not, update-grub is forced one time to include it, even if the installer chooses not to update-grub automatically going forward. A backup of the original grub.cfg will be saved.

The "uninstall.sh" script was rewritten to force update-grub if /boot/grub/grub.cfg exists, and save a backup of the overwritten grub.cfg.

Do NOT mix older file versions with newer ones from this repo. In particular, do not try to use the new version of "install.sh" with the old version of the repo, or the old "install.sh" with the updated version of the repo. 
