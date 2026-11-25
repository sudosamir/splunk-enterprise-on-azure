# Serial Console rescue: root shell without the agent, SSH or a password

> Verified on: Rocky Linux 9.9 Gen2, Trusted launch (Secure Boot on) / Azure portal, 2026-11-24 · Status: Reviewed

## What it is
- The **Serial Console** is the VM's virtual serial port (`ttyS0`), reached through the Azure host, not the network.
  It needs **boot diagnostics on**.
- Combined with GRUB and `rd.break`, it gives a root shell even when networking, the VM agent and SSH are all broken
  and no user has a password.

## Why it matters
- Run Command, Reset password (VMAccess) and every extension need the **VM agent**. When networking is broken, the
  agent is too, so they all fail.
- The guest's own logs (`/var/log/messages`, `/var/log/cloud-init.log`) keep **every** boot, including the last good
  one. That's how ISS-016 was found.

## How
1. Portal › VM › Help › **Serial console** (the VM must be running).
2. Toolbar **Restart VM ▾ › Restart VM**. Click into the console, press **`Esc`** once or twice until the GRUB menu
   shows.
3. **`e`** on the default entry. On the `linux ...` line (Gen2: `linux`, not `linux16`): **`Ctrl+E`** (end of
   line), add ` rd.break`, then **`Ctrl+X`**.
4. At `switch_root:/#`:
```bash
mount -o remount,rw /sysroot   # the real root, read-write
chroot /sysroot                # now the real system's tools and files
# ... read logs / fix files ...
touch /.autorelabel            # only if you created/changed files (no SELinux policy loaded here)
exit                           # leave the chroot
reboot -f
```

## Gotchas
- **`Esc` toggles** between the menu and the `grub>` shell. Stuck at `grub>`: type `normal`, then press an arrow key
  to stop the countdown.
- The last `console=` on the kernel line decides where the shell appears. Azure images have only `console=ttyS0`.
- Secure Boot does **not** block editing the GRUB entry (tested; not documented by Microsoft).
- Files written in `rd.break` are unlabeled. Without `/.autorelabel`, SELinux may deny access. The relabel boot takes
  1–3 min and reboots once more by itself.
- Prefer evidence first (read logs), then one change, then prove it. Setting a temporary password is a last resort:
  if the fix brings the agent back, use Run Command instead.

## Verify / troubleshoot
- `grep -E 'Failed|error' /var/log/messages | head`, and `grep -n '<iface>' /var/log/cloud-init.log`
- `ls -l --time-style=full-iso <dir>`: timestamps tell you **which boot** wrote a file.

## Official docs
- Serial console for Linux: <https://learn.microsoft.com/azure/virtual-machines/linux/serial-console>
- GRUB / single-user mode (`rd.break`; RHEL 7/8 text only): <https://learn.microsoft.com/troubleshoot/azure/virtual-machines/linux/serial-console-grub-single-user-mode>
- (verified 2026-11-24 via docs-verifier)

## Related
- ISS-016 · [`accelerated-networking-mana`](accelerated-networking-mana.md) · RHCSA "reset root password" (same `rd.break`)
