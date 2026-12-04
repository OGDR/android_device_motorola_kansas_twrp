# Changelog
# Kansas TWRP – Development Changelog

## December 4, 2026
Update Kansas TWRP configuration and recovery support

- Restore the two previously commented configuration lines
- Update Super partition backup handling to prevent duplicate selection
- Update SD card and USB OTG enablement settings
- Include latest recovery and backup-related fixes

## December 1, 2026
Added and enabled MicroSD card and USB OTG support (hardware testing pending).

## November 30, 2026

Fixed Vendor Persist mounting and partition path handling.

Fixed nested backup archive directory creation.

Added support for full partition path matching and nested mount-point paths.

Fixed Vendor Persist backup and restore.

Verified successful Vendor Persist backup and restore testing.

## November 26, 2026
fixed /persist` mount conflict (`Device or resource busy`) during backup by commenting out deleting the obselete '/persist' entry to eliminate"Device resource busy" mount error. Also took it out of twrp.flags. This the old obsolete way--> new way is mnt/vendor/persist

## November 25, 2026
### Fixed
- Added `mount_persist.sh` to mount the persist partition at `/mnt/vendor/persist`.
- Added an init service to execute the persist mount script.
- Changed the startup trigger to `twrp.modules.loaded=true` so persist mounts after TWRP loads its modules.
- Added the SELinux file context for `persist_block_device`.
- Added the corresponding `persist_block_device` SELinux type declaration.
- Verified automatic persist mounting after recovery startup.

### Backup##Needs Attention##
- Fix the `/persist` mount conflict (`Device or resource busy`) during backup.
- Fix TWRP's inability to locate `/mnt/vendor/persist` for backup size calculations.
- Verify persist backup and restore functionality.

## November 19, 2026
### Fixed
- Fixed MTP FunctionFS initialization in AIO compatibility mode.
- Added EP0 control endpoint handling and descriptor initialization before opening MTP data endpoints.
- Verified successful MTP initialization and confirmed access to internal storage and PDF files.
- Preserved ADB functionality alongside MTP.

**Source Code:** [OGDR/android_bootable_recovery – Commit 7e6c87d](https://github.com/OGDR/android_bootable_recovery/commit/7e6c87db85f2fbeff341f16d852cd47ff3ebe549)

### To Do
- [ ] Review and identify missing partitions in **Wipe → Advanced Wipe**.
- [ ] Verify available partition names, mount points, and wipe functionality.
- [x ] Test MTP file transfers in both directions.
- [x ] Fix MTP initialization when entering TWRP with the USB cable already connected. Currently, reconnecting the cable after boot and pressing Enable MTP restores connectivity.

To Do: Historical To Do Items
Fix MTP — get MTP working in recovery (service start, storage visible to PC, stable connect).

## November 17, 2026
Confirmed FBE / CE decrypt on Kansas with default (no lock) credential.
Decrypt_User uses synthetic-password path first when /data/system_de/0/spblob exists (system/vold/Decrypt.cpp).
Log path: Using synthetic password method → using secdis to decrypt spblob → spblob v2 / v3 → User 0 Decrypted Successfully.
Props: twrp.user.0.decrypt=1, twrp.all.users.decrypted=true, twrp.decrypt.done=true.
/data/media/0 shows real names; sizes report correctly.
Missing .pwd expected with no PIN/password; harmless.
Data restore completed; apps functional after restore.

### November 11, 2026

- Updated Kansas vendor blobs and libraries from firmware `W1VKS36H.9-12-11` to `W1VKS36H.9-12-12`.
- New firmware source: `KANSAS_G_SYS_W1VKS36H.9-12-12_subsidy-DISH_WILD_regulatory-DEFAULT_cid50_CFC`.
- Updated Trustonic/MobiCore components and registry files.
- Retained recovery-specific configuration and existing customizations.

### November 7, 2026

vold: Fix ownership of copied Keystore SQLite database

Updated `Decrypt.cpp` to explicitly set the ownership of copied Keystore SQLite database files to system:system (UID/GID 1000:1000) before applying restrictive permissions (0600). --> that file is my androi_system_vold repo

This ensures Keystore2 can properly access the database during recovery and prevents ownership-related access issues.

Fixed mnt root root to system system and permission 700 to 0771 in init.recovery.mt6835.rc for proper read or keystore would only work partially in recovery twrp

got rid of keystore2.rc no longer needed as it is initialized in init.recovery.mt6835.rc completley now

recovery: Disable TW_WORKAROUND_BACKUP_BUG

Removed the `-DTW_WORKAROUND_BACKUP_BUG` compiler flag from `bootable/recovery/Android.bp`, disabling the conditional backup exclusions and related workarounds in `partition.cpp`.

This restores normal TWRP Data partition size reporting and backup coverage, including `/data/data`, application data, contacts, and other user data that should normally be included in a Data backup.

### November 4, 2026 — TWRP Boot / Trustonic Crypto / FBE

Fixed the TWRP boot path following crypto/TEE initialization changes that caused recovery to get stuck on the boot animation.
Identified a Mobicore service crash caused by setpriority -20 failing when running as the system user; removed the priority setting.
Aligned TEE/crypto services with stock configurations where possible (user system / group system for TEE, KeyMint, Gatekeeper, and keystore2; Mobicore adjusted as needed).
Confirmed persist and tzapp mount paths and trustlet registry paths are present.
Fixed /data mounting so recovery reports a realistic size of approximately 110 GB total and 52 GB used instead of only a few gigabytes.
Confirmed partitions appear correctly under Mount.
Identified the remaining partial FBE issue: /data/media/0 still displays encrypted filenames instead of normal directories such as DCIM and Download.
TWRP continues to report "not all users decrypted," with user 0 decryption failing.
Confirmed that the device has no screen lock, so decryption must complete through the device-key/KeyMint path without PIN entry.

## To Do: Historical To Do Items

Capture logcat immediately after TWRP boot, focusing on decryption, KeyMint, Gatekeeper, and user 0.
Finish no-password device-key FBE decryption for user 0.
Verify /data/media/0 displays normal directory names (DCIM, Download, Android, etc.).
Confirm Internal Storage (/sdcard) in the TWRP UI matches the expected contents.
Retest Backup without the "not all users decrypted" warning, or document any multi-user limitations.
Check Wipe → Advanced partition list against the Mount list.
Investigate USB OTG for backups because the hardware SD reader is unreliable.
Optionally clean up remaining SELinux denials if they interfere with recovery crypto.


### November 1, 2026 — Independent TWRP Source Development

- Started transitioning Kansas TWRP development to OGDR's own independently maintained `TWRP16_KANSAS` source tree.
- Established a separate source environment for continued TWRP 16.0 development and future recovery versions.
- Preparing the first Kansas recovery build using the independent source tree.
- **Source Repository:** [TWRP16_KANSAS](https://github.com/OGDR/TWRP16_KANSAS/tree/main)

### To Do — Historic Priorities

1. **Partition visibility:** Investigate why System, Vendor, and Product do not appear in Advanced Wipe.
2. **Backup size calculation:** Investigate why Data initially reports 7.78 GB and reports 16.3 GB after selecting **Refresh Sizes**, despite stock showing approximately 110 GB total.
3. **Recovery cleanup:** Clean up the recovery environment once the remaining functional issues are resolved.
4. **Independent source repository:** After the new source build is successfully tested and boots, update the `TWRP16_KANSAS` source repository with the completed build and development information.

### October 26, 2026 — Data Decryption / Mount Fixes / Recovery Init

- Completed `/data` decryption support in TWRP.
- Confirmed that `/data` mounts successfully and reports its size, with encrypted data accessible in recovery.
- Fixed the mounts for `/mnt/vendor/persist` and `/mnt/vendor/persist/mcRegistry`.
- Added the `/mnt/vendor/persist/mobicore` mount.
- Corrected SELinux labeling for `/mnt/vendor/persist` and its `mobicore` subdirectory.
- Disabled `keystore2.rc` and enabled a customized KeyStore configuration through `init.recovery.mt6835.rc` for TWRP recovery.
- Identified partition visibility and backup size calculation issues during post-build testing.

#### Historical To Do Items

- Completed `/data` decryption support and verified that the encrypted data partition mounts successfully.
- Integrated and troubleshot Trustonic KeyMint and the remaining Trustonic/FBE requirements.
- Corrected SELinux labeling for `/mnt/vendor/tzapp` and `/mnt/vendor/persist`.
- Resolved SELinux policy build issues, restored `restorecon` functionality, and continued correcting file contexts, type definitions, and policy rules.

### October 25, 2026 — HIDL / AIDL Service Fixes

- Fixed a bug related to the HIDL service manager and service registration that was introduced by a repository sync.
- Fixed the source issue and rebuilt to verify the changes.
- Moved AIDL service fragments from the vendor location into the system location through individual build and test cycles.
- Confirmed that TWRP expects these AIDL service fragments under system for this setup.

### October 24, 2026 — SELinux File Contexts

- Corrected SELinux labeling for `/mnt/vendor/tzapp`, replacing rootfs-related labeling with the appropriate vendor data file context.

### October 23, 2026 — SELinux Policy / Trustonic

- Fixed additional SELinux type definitions and policy rules for the recovery environment.
- Continued refining policy for Trustonic and its associated security components.

### October 22, 2026 — SELinux Policy

- Fixed additional SELinux type definitions and policy rules.
- Continued improving SELinux labeling and support for Trustonic components in recovery.

### October 21, 2026 — SELinux Policy

- Fixed additional SELinux type definitions and policy rules.
- Continued policy cleanup for Trustonic TEE, Gatekeeper, KeyMint, and related components.

### October 20, 2026 — SELinux Policy / Trustonic

- Continued adding SELinux type definitions and policy rules.
- Added more Trustonic TAs and drivers associated with McRegistry.

### October 19, 2026 — SELinux Policy / File Contexts

- Added and corrected SELinux policy rules for Trustonic TEE, Gatekeeper, KeyMint, and related security components.
