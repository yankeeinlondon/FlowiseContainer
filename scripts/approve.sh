#!/usr/bin/env bash

# auto_confirm <p> <p>
# 
# is meant to confirm any interactive prompt which it encounters
auto_confirm() {
  local cmd="$*"
  if command -v expect >/dev/null 2>&1; then
    expect -c '
      log_user 1
      set timeout -1
      # Everything inside {...} is passed literally to bash -lc
      spawn -noecho bash -lc { \
        export NVM_DIR="$HOME/.nvm"; \
        [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"; \
        nvm use 22 >/dev/null; \
        which node; node -v; which pnpm; pnpm -v; \
        '"$cmd"' \
      }
      expect {
        -re {(?i)(y/n|yes/no|proceed|continue|accept|confirm|overwrite).*\\?} { send -- "y\r"; exp_continue }
        -re {(?i)press any key|continue}                                  { send -- "\r"; exp_continue }
        eof
      }
    '
  else
    # PTY fallback using script(1)
    ( while :; do printf 'y\n'; sleep 0.1; done ) |
      script -qfec 'bash -lc "
        export NVM_DIR=\"\$HOME/.nvm\";
        [ -s \"\$NVM_DIR/nvm.sh\" ] && . \"\$NVM_DIR/nvm.sh\";
        nvm use 22 >/dev/null;
        which node; node -v; which pnpm; pnpm -v;
        '"$cmd"'
      "' /dev/null
  fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    auto_confirm pnpm approve-build
fi
