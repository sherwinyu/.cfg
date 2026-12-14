# nvm takes about a second to load, most of it resolving the default version,
# so startup puts the default Node on PATH directly and nvm itself loads the
# first time `nvm` runs.
export NVM_DIR="$HOME/.nvm"

() {
  local alias_file=$NVM_DIR/alias/default version dir
  [[ -r $alias_file ]] && version=$(<$alias_file)
  version=${version#v}
  if [[ -n $version ]]; then
    dir=$NVM_DIR/versions/node/v$version
    # A partial alias such as "22" means the newest installed 22.x.
    if [[ ! -d $dir ]]; then
      local matches=($NVM_DIR/versions/node/v$version.*(N/nOn))
      dir=${matches[1]}
    fi
  fi
  if [[ -n $dir && -d $dir/bin ]]; then
    # Replace any nvm Node inherited from a parent shell, as `nvm use` does.
    path=($dir/bin ${path:#$NVM_DIR/versions/node/*/bin})
    export NVM_BIN=$dir/bin NVM_INC=$dir/include/node
  elif [[ -s $NVM_DIR/nvm.sh ]]; then
    # An alias like "lts/*" needs nvm to resolve it: load it now, the slow way.
    . "$NVM_DIR/nvm.sh"
  fi
}

if ! (( $+functions[nvm_ls] )); then
  nvm() {
    unfunction nvm
    [[ -s $NVM_DIR/nvm.sh ]] && . "$NVM_DIR/nvm.sh" --no-use
    [[ -s $NVM_DIR/bash_completion ]] && . "$NVM_DIR/bash_completion"
    nvm "$@"
  }
fi
