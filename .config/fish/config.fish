# Commands to run in interactive sessions can go here
if status is-interactive
    # No greeting
    set fish_greeting

    # Use starship
    function starship_transient_prompt_func
        starship module character
    end
    if test "$TERM" != "linux"
        starship init fish | source
        enable_transience
    end
    
    # Colors
    if test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
        cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    end

    # Aliases
    # kitty doesn't clear properly so we need to do this weird printing
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias celar "printf '\033[2J\033[3J\033[1;1H'"
    alias claer "printf '\033[2J\033[3J\033[1;1H'"
    alias pamcan pacman
    alias q 'qs -c ii'
    alias agy antigravity
    
    # Custom workspace & mode shortcuts
    alias vr '$HOME/.config/hypr/custom/scripts/launch_vr_workspace.sh'
    alias gamemode '$HOME/.config/hypr/custom/scripts/game_mode_toggle.sh'
    alias nightlight '$HOME/.config/hypr/custom/scripts/toggle_nightlight.sh'
    alias livewall '$HOME/.config/hypr/custom/scripts/toggle_live_wallpaper.sh'

    if test "$TERM" != "linux"
        alias ls 'eza --icons=auto --group-directories-first'
        alias ll 'eza -lah --icons=auto --group-directories-first --git'
        alias lt 'eza --tree --level=2 --icons=auto --group-directories-first'
    end
    if test "$TERM" = "xterm-kitty"
        alias ssh 'kitten ssh'
    end
    # One reliable dashboard per real Kitty window. Nested shells stay clean.
    if test "$TERM" = "xterm-kitty"; and not set -q FASTFETCH_SHOWN
        set -gx FASTFETCH_SHOWN 1
        fastfetch
    end
end


# Added by Antigravity CLI installer
set -gx PATH "/home/hessoruby/.local/bin" $PATH
