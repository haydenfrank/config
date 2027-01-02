function fish_prompt -d "Write out the prompt"
    # This shows up as USER@HOST /home/user/ >, with the directory colored
    # $USER and $hostname are set by fish, so you can just use them
    # instead of using `whoami` and `hostname`
    printf '%s@%s %s%s%s > ' $USER $hostname \
        (set_color $fish_color_cwd) (prompt_pwd) (set_color normal)
end

if status is-interactive # Commands to run in interactive sessions can go here

    # No greeting
    set fish_greeting
    set fish_transient_prompt 1
    
    # Use starship
    starship init fish | source
    zoxide init --cmd cd fish | source 

    # Aliases
    alias celar "clear"
    alias claer "clear"
    alias ls 'eza --icons'
    alias gl "git log --oneline --pretty=oneline"
    alias gco "git checkout"
    alias fd "fd -H"
    alias locate='fd -H -I "$argv" / 2>/dev/null'
end
