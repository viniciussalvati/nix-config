if $env.FNM_DIR? == null {
  fnm env --shell zsh | import-env
}
