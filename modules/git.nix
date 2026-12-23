{ ... }:

{
  programs.git = {
    enable = true;
    includes = [
      { path = "~/.config/git/local.gitconfig"; }
    ];
    settings = {
      alias = {
        tree = "log --oneline --decorate --graph";
        b = "branch -a";
        mr = "!sh -c 'git fetch $1 merge-requests/$2/head:mr-$1-$2 && git checkout mr-$1-$2' -";
      };
    };
  };
}
