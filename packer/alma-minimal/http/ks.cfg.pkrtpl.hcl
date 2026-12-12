# AlmaLinux Kickstart
# Ref: https://wiki.almalinux.org/documentation/kickstart-guide.html
text
skipx
eula --agreed
firstboot --disable

# Localization
lang en_US.UTF-8
keyboard us
timezone UTC --utc
timesource --ntp-server=pool.ntp.org

# Network — DHCP during build (on vmbr0)
network --bootproto=dhcp --device=link --activate --onboot=yes

rootpw --plaintext ${root_password}

# Partitioning
clearpart --all --initlabel
autopart --type=lvm

# Bootloader
bootloader --append="crashkernel=no"

# SELinux
selinux --enforcing

# Firewall — allow SSH
firewall --enabled --ssh

# Services
services --enabled=sshd

# Minimal package set — additional packages installed by provisioning script
%packages --ignoremissing
@^minimal-environment
%end

# Post-install
%post --log=/root/ks-post.log
dnf install -y qemu-guest-agent cloud-init
systemctl enable sshd
systemctl enable qemu-guest-agent
systemctl enable cloud-init cloud-init-local cloud-config cloud-final
echo "PermitRootLogin yes" > /etc/ssh/sshd_config.d/99-packer.conf
%end

reboot
