{ ... }:

{
  # Manage gpg-agent.conf while keeping Debian's system gpg-agent & pinentry
  home.file.".gnupg/gpg-agent.conf".text = ''
    pinentry-program /usr/bin/pinentry
    no-grab
    default-cache-ttl 1800
    enable-ssh-support
  '';
}
