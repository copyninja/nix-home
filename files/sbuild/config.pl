# ~/.config/sbuild/config.pl

# Rootless unshare backend via mmdebstrap
$chroot_mode = 'unshare';
$unshare_mmdebstrap_auto_create = 1;
$unshare_mmdebstrap_keep_tarball = 1;
# Consider tarballs outdated after 7 days (seconds)
$unshare_mmdebstrap_max_age = 604800;

# Automatically run lintian after a successful build
$run_lintian = 1;
$lintian_opts = ['-i', '-I'];

# Uncomment to also run autopkgtest after build:
# $run_autopkgtest = 1;
# $autopkgtest_opts = ['--apt-upgrade', '--', 'unshare', '-r', '%r'];

1;
