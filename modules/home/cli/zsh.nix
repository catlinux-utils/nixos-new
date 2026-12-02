{
  lib,
  osConfig,
  config,
  pkgs,
  ...
}:
{
  config = lib.mkIf osConfig.cfg.home.shell.enable {
    # command-not-found lives in cli/nix-index.nix (single owner of programs.nix-index)

    programs.zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      completionInit = ''
        autoload -U compinit && compinit
        zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
      '';
      history = {
        size = 10000;
        save = 10000;
        path = "${config.xdg.dataHome}/zsh/history";
        ignoreDups = true;
        share = true;
      };
      shellAliases = {
        cat = "bat";
        # lsd's zsh integration defines its own ls/ll/la — keep the custom ones
        ls = lib.mkForce "lsd";
        ll = lib.mkForce "lsd -l";
        la = lib.mkForce "lsd -la";
        l = "ll";
      };

      # the catlinux prompt theme — replaces starship (the theme owns the prompt)
      plugins = [
        {
          name = "catlinux-zsh-theme";
          file = "catlinux.zsh-theme";
          src = pkgs.fetchFromGitHub {
            owner = "catlinux-utils";
            repo = "catlinux-zsh-theme";
            rev = "9b322e025e75e8704523b1ee84cf2e3ca90824c0";
            sha256 = "sha256-8bTuKIldIQZhpLtex2RsDiJt76nduml/B6tsxNPSoeU=";
          };
        }
      ];

      # ollama subcommand + model completions
      initContent = ''
        # plain command-not-found until the nix-index DB exists (initContent
        # runs after integrations, so this wins on DB-less shells)
        if ! [ -e "$HOME/.cache/nix-index/files" ]; then
          command_not_found_handler() {
            echo "zsh: command not found: $1" >&2
            return 127
          }
        fi

        _ollama_models() {
          local -a models excluded
          excluded=("$@")
          models=(''${(f)"$(ollama list 2>/dev/null | tail -n +2 | awk '{print $1}')"})
          if (( $#excluded > 0 )); then
            models=($${models:|excluded})
          fi
          compadd -a models
        }

        _ollama() {
          local curcontext="$curcontext" state line
          typeset -A opt_args
          local -a commands launch_integrations

          commands=(
            'serve:Start Ollama'
            'create:Create a model from a Modelfile'
            'show:Show information for a model'
            'run:Run a model'
            'stop:Stop a running model'
            'pull:Pull a model from a registry'
            'push:Push a model to a registry'
            'signin:Sign in to ollama.com'
            'signout:Sign out from ollama.com'
            'list:List models'
            'ps:List running models'
            'cp:Copy a model'
            'rm:Remove a model'
            'launch:Launch the Ollama menu or an integration'
            'help:Help about any command'
          )

          launch_integrations=(
            'claude:Claude Code'
            'chatgpt:ChatGPT'
            'codex:Codex'
            'copilot:Copilot CLI'
            'droid:Droid'
            'dsh:DeepSeek Harness'
            'hermes:Hermes Agent'
            'hermes-desktop:Hermes Desktop'
            'kimi:Kimi Code CLI'
            'muse:Muse Code'
            'omp:OMP'
            'openclaw:OpenClaw'
            'opencode:OpenCode'
            'pi:Pi'
            'pool:Pool'
            'qwen:Qwen Code'
            'vscode:VS Code'
            'cline:Cline'
          )

          _arguments -C \
            '(- *)'{-h,--help}'[Show help for ollama]' \
            '--nowordwrap[Do not wrap words to the next line automatically]' \
            '--verbose[Show timings for response]' \
            '(- *)'{-v,--version}'[Show version information]' \
            '1: :->command' \
            '*:: :->args'

          case $state in
            (command)
              _describe -t commands 'ollama commands' commands
              ;;
            (args)
              case $line[1] in
                (run)
                  _arguments \
                    '(- *)'{-h,--help}'[Show help]' \
                    '--ask=[Ask a decision model a question]:question:' \
                    '--choice=[Add a label for the preceding --ask]:label' \
                    '--dimensions=[Truncate output embeddings to specified dimension]:dimensions' \
                    '--format=[Response format]:format' \
                    '--hidethinking[Hide thinking output]' \
                    '--insecure[Use an insecure registry]' \
                    '--keepalive=[Duration to keep a model loaded]:duration' \
                    '--level=[Add a level to score the preceding --ask on]:level' \
                    '--nowordwrap[Do not wrap words to the next line automatically]' \
                    '--think=-[Enable thinking mode]:mode:(true false high medium low)' \
                    '--truncate[Truncate inputs exceeding context length]' \
                    '--verbose[Show timings for response]' \
                    '--voice=[Voice to speak with]:voice' \
                    '1:model:_ollama_models' \
                    '2:prompt:'
                  ;;
                (create)
                  _arguments \
                    '(- *)'{-h,--help}'[Show help]' \
                    '--combine=[Create a manifest list from comma-separated local models]:models:' \
                    '--draft-quantize=[Quantize safetensors draft model to this level]:level:' \
                    '(-f --file)'{-f,--file}'=[Name of the Modelfile]:file:_files' \
                    '--force[Continue local creation when MLX validation fails]' \
                    '(-q --quantize)'{-q,--quantize}'=[Quantize safetensors model to this level]:level:' \
                    '1:model:'
                  ;;
                (show)
                  _arguments \
                    '(- *)'{-h,--help}'[Show help]' \
                    '--license[Show license of a model]' \
                    '--modelfile[Show Modelfile of a model]' \
                    '--parameters[Show parameters of a model]' \
                    '--system[Show system message of a model]' \
                    '--template[Show template of a model]' \
                    '(-v --verbose)'{-v,--verbose}'[Show detailed model information]' \
                    '1:model:_ollama_models'
                  ;;
                (pull)
                  _arguments \
                    '(- *)'{-h,--help}'[Show help]' \
                    '--insecure[Use an insecure registry]' \
                    '1:model:_ollama_models'
                  ;;
                (push)
                  _arguments \
                    '(- *)'{-h,--help}'[Show help]' \
                    '--insecure[Use an insecure registry]' \
                    '1:model:_ollama_models'
                  ;;
                (stop)
                  _arguments \
                    '(- *)'{-h,--help}'[Show help]' \
                    '*:model:->model'
                  if [[ $$state == model ]]; then
                    local -a selected_models
                    selected_models=($${(@)words[2,CURRENT-1]})
                    _ollama_models "$${selected_models[@]}"
                  fi
                  ;;
                (rm)
                  _arguments \
                    '(- *)'{-h,--help}'[Show help]' \
                    '*:model:->model'
                  if [[ $$state == model ]]; then
                    local -a selected_models
                    selected_models=($${(@)words[2,CURRENT-1]})
                    _ollama_models "$${selected_models[@]}"
                  fi
                  ;;
                (cp)
                  _arguments \
                    '(- *)'{-h,--help}'[Show help]' \
                    '1:source:_ollama_models' \
                    '2:destination:'
                  ;;
                (launch)
                  _arguments \
                    '(- *)'{-h,--help}'[Show help]' \
                    '--config[Configure without launching]' \
                    '--restore[Restore an integration to its default profile]' \
                    '(-y --yes)'{-y,--yes}'[Automatically answer yes to confirmation prompts]' \
                    '(-m --model)'{-m,--model}'=[Model to use]:model:_ollama_models' \
                    '1:integration:->integration' \
                    '*:: :_normal'
                  if [[ $state == integration ]]; then
                    _describe -t integrations 'integrations' launch_integrations
                  fi
                  ;;
                (list|ls|ps|serve|start|signin|signout)
                  ;;
                (help)
                  _describe -t commands 'ollama commands' commands
                  ;;
              esac
              ;;
          esac
        }

        compdef _ollama ollama
      '';
    };

    programs.fzf.enable = true;
    programs.lsd = {
      enable = true;
      enableZshIntegration = true;
    };
    programs.btop = {
      enable = true;
      # AMD GPU monitoring
      package = pkgs.btop.override { rocmSupport = true; };
      settings = {
        color_theme = "TTY";
        theme_background = false;
        update_ms = 2000;
        rounded_corners = true;
      };
    };
    programs.bat.enable = true;
    programs.zoxide.enable = true;
    programs.atuin = {
      enable = true;
      # keep plain zsh history on ↑ (atuin's TUI), atuin search stays on ctrl-r
      flags = [ "--disable-up-arrow" ];
    };
    programs.yazi.enable = true;
    programs.lazygit.enable = true;
    programs.tealdeer.enable = true;

    # general-purpose utilities (no programs.* wrapper); the heavy tails are
    # per-host kill switches — the installer ISO turns them off (closure size)
    home.packages =
      with pkgs;
      [
        fastfetch
        onefetch
        tokei
        ffmpeg
        ncdu
        duf
        unzip
        p7zip
        nix-tree
      ]
      ++ lib.optionals osConfig.cfg.home.yt-dlp.enable [ yt-dlp ]
      ++ lib.optionals osConfig.cfg.home.prefetchTools.enable [
        nix-prefetch-git
        nix-prefetch-github
      ];
  };
}
