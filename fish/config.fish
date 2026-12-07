# Vars.

set --export EDITOR nvim
set --export LANG C.UTF-8
set --export MANPAGER "nvim -c Man!"
fish_add_path --path ~/.cargo/bin ~/.local/bin
fish_add_path --path /home/linuxbrew/.linuxbrew/bin/

if status is-interactive
    # Abbrs.

    abbr --add g git

    abbr --add ba bat
    abbr --add co cargo
    abbr --add nv nvim
    abbr --add zs z seed

    abbr --add gi git
    abbr --add ga git add
    abbr --add gb git branch
    abbr --add gc git commit
    abbr --add gd git diff
    abbr --add gf git fetch
    abbr --add gl git log
    abbr --add gm git merge
    abbr --add gp git push
    abbr --add gr git restore
    abbr --add gs git status

    abbr --add gsw git switch
    abbr --add gll git log --all --oneline --graph -20
    abbr --add gbd git branch -D
    abbr --add cls clear

    abbr --add conf $EDITOR ~/codespace/seed/fish/config.fish

    # Keybinds.

    fish_hybrid_key_bindings
    bind --user -M insert ctrl-n down-or-search
    bind --user -M insert ctrl-j down-or-search
    bind --user -M insert ctrl-k up-or-search
    bind --user -M insert ctrl-f nextd-or-forward-word
    bind --user -M insert ctrl-\; execute
    bind --user L end-of-line
    bind --user H beginning-of-line

    # Integrations

    # zoxide
    if command --query zoxide
        zoxide init fish | source
    end

    # fzf
    if command --query fzf
        fzf --fish | source
    end

    # yazi
    if command --query yazi
        function y
            set tmp (mktemp -t "yazi-cwd.XXXXXX")
            command yazi $argv --cwd-file="$tmp"
            if read -z cwd <"$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
                builtin cd -- "$cwd"
            end
            command rm -f -- "$tmp"
        end
    end
end
