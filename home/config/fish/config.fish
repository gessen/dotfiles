## Noninteractive

# Create cache directory
test -d $__fish_cache_dir; or mkdir -p $__fish_cache_dir

# Add locally installed binaries
fish_add_path -P $HOME/.local/bin

### XDG

# Set XDG dir vars locally
set -l xdg_config_home_rel .config
set -l xdg_config_home $HOME/$xdg_config_home_rel
set -l xdg_cache_home $HOME/.cache
set -l xdg_data_home $HOME/.local/share
set -l xdg_state_home $HOME/.local/state

# Partial XDG support
set -gx ANSIBLE_HOME $xdg_config_home/ansible
set -gx BUNDLE_USER_CACHE $xdg_cache_home/bundle
set -gx BUNDLE_USER_CONFIG $xdg_config_home/bundle
set -gx BUNDLE_USER_PLUGIN $xdg_data_home/bundle
set -gx CARGO_HOME $xdg_data_home/cargo
set -gx CODEX_HOME $xdg_config_home/codex
set -gx COPILOT_HOME $xdg_config_home/copilot
set -gx DOCKER_CONFIG $xdg_config_home/docker
set -gx GEM_HOME $xdg_data_home/gem
set -gx GEM_SPEC_CACHE $xdg_cache_home/gem
set -gx GNUPGHOME $xdg_data_home/gnupg
set -gx GTK2_RC_FILES $xdg_config_home/gtk-2.0/settings.ini
set -gx NPM_CONFIG_USERCONFIG $xdg_config_home/npm/npmrc
set -gx PI_CONFIG_DIR $xdg_config_home_rel/omp
set -gx RIPGREP_CONFIG_PATH $xdg_config_home/ripgrep/config
set -gx RUSTUP_HOME $xdg_data_home/rustup

### Editor

if type -q emacs
    # Set both EDITOR and VISUAL to emacsclient with autostarted server
    set -gx EDITOR emacsclient --create-frame
    set -gx VISUAL $EDITOR
end

# emacsclient starts emacs in daemon mode if it can't connect to it
set -gx ALTERNATE_EDITOR

### Bat

if type -q bat
    # Use bat as MANPAGER
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
    set -gx MANROFFOPT -c
end

### Cargo

# Add locally installed cargo
fish_add_path -P $CARGO_HOME/bin

### CMake

# By default, use nproc number of threads
set -gx CMAKE_BUILD_PARALLEL_LEVEL (nproc)

# Generates compile_commands.json by default
set -gx CMAKE_EXPORT_COMPILE_COMMANDS ON

if type -q ninja
    # Use Ninja by default
    set -gx CMAKE_GENERATOR Ninja
end

if type -q sccache
    # Use sccache by default
    set -gx CMAKE_C_COMPILER_LAUNCHER sccache
    set -gx CMAKE_CXX_COMPILER_LAUNCHER sccache
else if type -q ccache
    # Use ccache as fallback
    set -gx CMAKE_C_COMPILER_LAUNCHER ccache
    set -gx CMAKE_CXX_COMPILER_LAUNCHER ccache
end

# Output should be logged for failed tests
set -gx CTEST_OUTPUT_ON_FAILURE ON

# Report CTest progress by repeatedly updating the same line
set -gx CTEST_PROGRESS_OUTPUT ON

### Input Method framework
if type -q fcitx5
    set -gx XMODIFIERS @im=fcitx
end

### Kitty

if type -q kitty
    set -q TERMINFO; or set -gx TERMINFO (readlink -f (which kitty) | \
        string replace bin/kitty lib/kitty/terminfo)
end

### Mise

if type -q mise
    set -l mise_init $__fish_cache_dir/mise-init.fish
    if test (type -p mise) -nt $mise_init; or ! test -s $mise_init
        mise activate --shims >$mise_init
    end
    source $mise_init
end

### Ninja

# Include the current load to the ninja status
set -gx NINJA_STATUS "[%s/%f/%t] (j%r/%es/%Es/%P) "

### Perforce

# Needed by perforce
set -gx P4CONFIG .perforce
set -gx P4EDITOR $EDITOR

### Ruby

# Add locally installed gems
fish_add_path -P $GEM_HOME/bin

### SSH

# Use graphical SSH prompt
if test -x /usr/bin/ksshaskpass
    set -gx SSH_ASKPASS /usr/bin/ksshaskpass
    set -gx SSH_ASKPASS_REQUIRE prefer
end

### Stormcloud

# Needed to build Stormcloud
set -gx BUILD_OS alsi22
# set -gx CROSS_CONFIG $HOME/.nix-profile/opt/ew-buildenv/Cross_$BUILD_OS.toml

# Needed by dewploy
set -gx GHOST_IP 198.18.132.36

# Needed by e2e tests
set -gx EW_ENSURE_AUDIT_PASSING false
set -gx EW_ENSURE_NOT_SUSPENDED false
set -gx EW_FALLBACK_TO_SSH_BUNDLES false
set -gx EW_LOG_LEVEL 0

### Early exit

status is-interactive || return

## Interactive

# Help Emacs
if test "$TERM" = dumb
    return
end

# Disable greeting
set fish_greeting

### Command line

function copy-prev-shell-word -d "Copy previous word"
    set --local cmd (commandline --tokens-expanded)
    commandline --insert $cmd[-1]
end

# Use [M-a] and [M-e] for the same effect as [C-a] and [C-e] respectively
bind alt-a beginning-of-line
bind alt-e end-of-line

# Edit the current command line in $EDITOR with [C-x C-e]
bind ctrl-x,ctrl-e edit_command_buffer

bind alt-m copy-prev-shell-word

# Prefix search with [M-S-up] and [M-S-down]
bind alt-shift-up history-prefix-search-backward
bind alt-shift-down history-prefix-search-forward

# Expand current token with [C-M-e]
bind ctrl-alt-e 'commandline -rt -- (commandline -xt | string escape | string join " ")'

### Files and directories

function bak -d "Backup files"
    for f in $argv
        if not test -e $f
            echo "No such file or directory: $f"
            continue
        end
        set -f f (string replace --regex "/+\$" "" $f)
        if test -d $f
            rsync --archive --compress -hhh --info=progress2 $f/ $f.bk
        else
            rsync --archive --compress -hhh --info=progress2 $f $f.bk
        end
    end
end

function mkcd --wraps mkdir -d "mkdir + cd"
    mkdir -p $argv[1..-1]
    and cd $argv[-1]
end

# Human readable output by default
abbr -a df df --human-readable
abbr -a free free --human

### Paging

# Automatically exit the second time it reaches end-of-file
set -g LESS --quit-at-eof

# Automatically exit if the entire file can be displayed on the first screen
set -g LESS --quit-if-one-screen $LESS

# Ignore case in searches; that is, uppercase and lowercase are considered
# identical. This option is ignored if any uppercase letters appear in the
# search pattern
set -g LESS --ignore-case $LESS

# Prompt verbosely with the percent into the file
set -g LESS --LONG-PROMPT $LESS

# Display "raw" control characters. The default is to display control characters
# using the caret notation
set -g LESS --RAW-CONTROL-CHARS $LESS

# Disable sending the termcap initialization and deinitialization strings to the
# terminal. This is sometimes desirable if the deinitialization string does
# something unnecessary, like clearing the screen
set -g LESS --no-init $LESS

# Temporarily highlight the first "new" line after a forward movement of a full
# page. The first "new" line is the line immediately following the line
# previously at the bottom of the screen. Also highlights the target line after
# a g or p command. The highlight is removed at the next command which causes
# movement
set -g LESS --hilite-unread $LESS

# Change the default scrolling window size to WINDOW_SIZE-4 lines
set -g LESS --window=-4 $LESS

# Specify the default number of positions to scroll horizontally in the
# RIGHTARROW and LEFTARROW commands
set -g LESS --shift=5 $LESS

# Squeeze consecutive blank lines into a single blank line
set -g LESS --squeeze-blank-lines $LESS

# Enable mouse input
set -g LESS --mouse --wheel-lines=3 $LESS

set -gx LESS $LESS

### Editor

if type -q fzf; and type -q fd
    function ef -d "Open selected files with EDITOR or xdg-open with fd+fzf"
        set -f fd_cmd fd --type file --color=always --print0
        set -f fzf_execute '$EDITOR {+}'
        set -f fzf_open 'for file in {+}; xdg-open "$file" 2>/dev/null; end'
        set -f fzf_cmd fzf \
            --ansi \
            --layout=reverse \
            --exit-0 \
            --multi \
            --read0 \
            --preview="bat --style=default --color=always \
        --theme=$fish_terminal_color_theme \
        {}" \
            --preview-window="up,60%" \
            --bind="enter:execute($fzf_execute)+deselect-all" \
            --bind="ctrl-o:execute-silent($fzf_open)+deselect-all"
        $fd_cmd $argv | $fzf_cmd
    end
end

if type -q fzf; and type -q rg
    function eg -d "Open files with EDITOR with rg+fzf"
        test (count $argv) -gt 0; or return

        set -f rg_cmd rg \
            --no-heading \
            --line-number \
            --column \
            --with-filename \
            --color=always

        if string match -q 'emacs*' -- $EDITOR[1]
            set -f awk_format '{printf "+%s:%s%c%s%c", $2, $3, 0, $1, 0}'
        else
            set -f awk_format '{printf "%s:%s:%s%c", $1, $2, $3, 0}'
        end

        set -f fzf_execute "printf '%s\n' {+1..3} \
        | awk -F: '$awk_format' \
        | xargs -0 $EDITOR"

        set -f fzf_cmd fzf \
            --ansi \
            --layout=reverse \
            --exit-0 \
            --multi \
            --delimiter=: \
            --preview="bat --style=default --color=always \
        --theme=$fish_terminal_color_theme \
        --highlight-line={2} -- {1}" \
            --preview-window="up,60%,+{2}+3/3,~3" \
            --bind="enter:execute($fzf_execute)+deselect-all"

        $rg_cmd $argv | $fzf_cmd
    end
end

if type -q fzf; and type -q ast-grep
    function ast-eg -d "Open files with EDITOR with ast-grep+fzf"
        test (count $argv) -gt 0; or return

        set -f ast_grep_cmd ast-grep run \
            --heading=never \
            --color=always \
            --pattern

        if string match -q 'emacs*' -- $EDITOR[1]
            set -f awk_format '{printf "+%s%c%s%c", $2, 0, $1, 0}'
        else
            set -f awk_format '{printf "%s:%s%c", $1, $2, 0}'
        end

        set -f fzf_execute "printf '%s\n' {+1..3} \
        | awk -F: '$awk_format' \
        | xargs -0 $EDITOR"

        set -f fzf_cmd fzf \
            --ansi \
            --layout=reverse \
            --exit-0 \
            --multi \
            --delimiter=: \
            --preview="bat --style=default --color=always \
        --theme='$fish_terminal_color_theme' \
        --highlight-line={2} -- {1}" \
            --preview-window="up,60%,+{2}+3/3,~3" \
            --bind="enter:execute($fzf_execute)+deselect-all"
        $ast_grep_cmd $argv | $fzf_cmd
    end
end

if type -q emacs
    abbr -a e emacs
    abbr -a et emacs --tty

    abbr -a ec emacsclient --tty
    abbr -a ecg emacsclient --create-frame --no-wait
    abbr -a mg emacsclient --tty --eval '"(magit-status)"'
    abbr -a mj emacsclient --tty --eval '"(majutsu-log)"'
    abbr -a mgg emacsclient --create-frame --no-wait --eval '"(magit-status)"'
    abbr -a mjg emacsclient --create-frame --no-wait --eval '"(majutsu-log)"'
end

abbr -a se EDITOR='(which $EDITOR)' sudoedit

if test "$INSIDE_EMACS" = ghostel
    abbr -a f ghostel_cmd find-file
    abbr -a g ghostel_cmd magit-status-setup-buffer '(pwd)'
    abbr -a j ghostel_cmd majutsu-log-setup-buffer
end

### History

abbr -a hm history merge
abbr -a hcs history clear-session

### Git

if type -q git
    function git-master-branch -d "Print Git master branch"
        git rev-parse --git-dir &>/dev/null; or return
        for ref in refs/heads/{master,main,trunk}
            if git show-ref --verify --quiet $ref
                echo $ref | string replace refs/heads/ ""
                return
            end
        end
        for ref in refs/remotes/origin/{master,main,trunk}
            if git show-ref --verify --quiet $ref
                echo $ref | string replace refs/remotes/origin/ ""
                return
            end
        end
    end

    function git-develop-branch -d "Print Git develop branch"
        git rev-parse --git-dir &>/dev/null; or return
        for ref in refs/heads/{dev,devel,develop}
            if git show-ref --verify --quiet $ref
                echo $ref | string replace refs/heads/ ""
                return
            end
        end
        for ref in refs/remotes/origin/{dev,devel,develop}
            if git show-ref --verify --quiet $ref
                echo $ref | string replace refs/remotes/origin/ ""
                return
            end
        end
    end

    function git-wip -d "Commit all changes in Git tree"
        git add --all || return 128
        git rm (git ls-files --deleted) 2>/dev/null
        git commit --no-verify --no-gpg-sign --message --wip--
    end

    function git-unwip -d "Reset last commit if it was WIP"
        git rev-list --max-count=1 --format="%s" HEAD | grep --quiet "\--wip--"
        and git reset HEAD~1
    end

    function git-unwip-all -d "Reset all WIP commits"
        set -f commit (git log --grep="--wip--" --invert-grep --max-count=1 \
        --format=format:%H)
        if test -n "$commit"; and test "$commit" != (git rev-parse HEAD)
            git reset $commit
        end
    end

    abbr -a ga git add
    abbr -a gaa git add --all
    abbr -a gap git add --patch
    abbr -a gau git add --update

    abbr -a gbs git bisect
    abbr -a gbsb git bisect bad
    abbr -a gbsg git bisect good
    abbr -a gbsr git bisect reset
    abbr -a gbss git bisect start

    abbr -a gbl git blame -w

    abbr -a gb git branch
    abbr -a gba git branch --all
    abbr -a gbd git branch --delete
    abbr -a gbD git branch --delete --force
    abbr -a gbg git branch -vv '|' grep '": gone\]"'
    abbr -a gbm git branch --move
    abbr -a gbnm git branch --no-merged
    abbr -a gbr git branch --remote

    abbr -a gco git checkout
    abbr -a gcd git checkout '(git-develop-branch)'
    abbr -a gcm git checkout '(git-master-branch)'

    abbr -a gcp git cherry-pick
    abbr -a gcpa git cherry-pick --abort
    abbr -a gcpc git cherry-pick --continue

    abbr -a gclean git clean --interactive -d

    abbr -a gcl git clone
    abbr -a gcl1 git clone --depth=1

    abbr -a gc git commit
    abbr -a gcs git commit --gpg-sign
    abbr -a gcss git commit --gpg-sign --signoff
    abbr -a gc! git commit --amend
    abbr -a gcn! git commit --no-edit --amend
    abbr -a gcs! git commit --gpg-sign --amend
    abbr -a gcss! git commit --gpg-sign --signoff --amend

    abbr -a gcf git config --list
    abbr -a gdct git describe --tags '(git rev-list --tags --max-count=1)'

    abbr -a gd git diff
    abbr -a gds git diff --staged
    abbr -a gd2 git -c delta.side-by-side=hunk diff
    abbr -a gd2s git -c delta.side-by-side=hunk diff --staged
    abbr -a gdt git -c pager.diff='"delta tui"' diff
    abbr -a gdts git -c pager.diff='"delta tui"' diff --staged
    abbr -a gdn git -c pager.diff=diffnav diff
    abbr -a gdns git -c pager.diff=diffnav diff --staged
    abbr -a gdw git diff --word-diff
    abbr -a gdws git diff --word-diff --staged
    abbr -a gdu git diff @{upstream}
    abbr -a gduc git diff @ @{upstream}
    abbr -a gdtool git difftool
    abbr -a gdtoolg git difftool --gui

    abbr -a gf git fetch

    abbr -a gF git pull

    abbr -a gcount git shortlog --summary --numbered
    abbr -a gl git log
    abbr -a glg git log --graph --pretty='"%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset"'
    abbr -a glga git log --graph --pretty='"%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset"' --all
    abbr -a glgd git log --graph --pretty='"%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset"'
    abbr -a glgs git log --graph --pretty='"%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset"' --stat
    abbr -a glo git log --oneline
    abbr -a glog git log --oneline --graph --all
    abbr -a gls git log --stat
    abbr -a glsp git log --stat --patch

    abbr -a gignored git ls-files -t '|' string match "'S *'"

    abbr -a gm git merge
    abbr -a gmff git merge --ff-only
    abbr -a gma git merge --abort
    abbr -a gmc git merge --continue
    abbr -a gms git merge --squash
    abbr -a gmtool git mergetool
    abbr -a gmtoolg git mergetool --gui

    abbr -a gp git push
    abbr -a gpf git push --force-with-lease --force-if-includes

    abbr -a grb git rebase
    abbr -a grba git rebase --abort
    abbr -a grbc git rebase --continue
    abbr -a grbi git rebase --interactive
    abbr -a grbd git rebase '(git-develop-branch)'
    abbr -a grbm git rebase '(git-master-branch)'
    abbr -a grbod git rebase origin/'(git-develop-branch)'
    abbr -a grbom git rebase origin/'(git-master-branch)'
    abbr -a grbud git rebase upstream/'(git-develop-branch)'
    abbr -a grbum git rebase upstream/'(git-master-branch)'

    abbr -a gr git remote
    abbr -a grv git remote --verbose

    abbr -a gpristine git reset --hard '&&' git clean --force -dfx -e /.jj
    abbr -a grh git reset
    abbr -a grhh git reset --hard
    abbr -a grhu git reset --hard @{upstream}

    abbr -a grs git restore
    abbr -a grss git restore --source
    abbr -a grst git restore --staged

    abbr -a grm git rm
    abbr -a grmc git rm --cached

    abbr -a gsh git show
    abbr -a gshs git show --stat
    abbr -a gshn git show --no-patch

    abbr -a gsta git stash push
    abbr -a gstc git stash clear
    abbr -a gstd git stash drop
    abbr -a gstl git stash list
    abbr -a gstp git stash pop
    abbr -a gsts git stash show --patch
    abbr -a gstu git stash push --include-untracked

    abbr -a gst git status
    abbr -a gsl git status --long

    abbr -a gsd git switch '(git-develop-branch)'
    abbr -a gsm git switch '(git-master-branch)'
    abbr -a gsw git switch
    abbr -a gswc git switch --create
    abbr -a gswd git switch --detach

    abbr -a gta git tag --annotate
    abbr -a gts git tag --sign
    abbr -a gtv git tag '|' sort -V

    abbr -a gignore git update-index --skip-worktree
    abbr -a gunignore git update-index --no-skip-worktree

    abbr -a gw git worktree
    abbr -a gwa git worktree add
    abbr -a gwl git worktree list
    abbr -a gwr git worktree remove

    abbr -a gwip git-wip
    abbr -a gunwip git-unwip
    abbr -a gunwipall git-unwip-all
end

### Jujutsu

if type -q jj
    abbr -a ja jj arrange

    abbr -a jaba jj abandon

    abbr -a jabs jj absorb
    abbr -a jabsi jj absorb --interactive

    abbr -a jbs jj bisect run --range

    abbr -a jb jj bookmark
    abbr -a jba jj bookmark advance
    abbr -a jbc jj bookmark create
    abbr -a jbd jj bookmark delete
    abbr -a jbf jj bookmark forget
    abbr -a jbl jj bookmark list
    abbr -a jbm jj bookmark move
    abbr -a jbr jj bookmark rename
    abbr -a jbt jj bookmark track

    abbr -a jc jj commit
    abbr -a jci jj commit --interactive

    abbr -a jde jj describe

    abbr -a jd jj diff
    abbr -a jdp jj diff -r @-
    abbr -a jdr jj diff -r
    abbr -a jd2 jj diff --config ui.pager='"delta --side-by-side hunk"'
    abbr -a jdn jj diff --config ui.pager=diffnav

    abbr -a je jj edit
    abbr -a jep jj edit @-

    abbr -a jf jj git fetch

    abbr -a ji jj git init

    abbr -a jl jj log
    abbr -a jlo jj log -r ..@
    abbr -a jlog jj log -r "'all()'"
    abbr -a jls jj log -r "'stack()'"

    abbr -a jm jj metaedit
    abbr -a jm! jj metaedit --update-author-timestamp

    abbr -a jn jj new
    abbr -a jnt jj new "'trunk()'"

    abbr -a jp jj git push
    abbr -a jpb jj git push --bookmark
    abbr -a jpc jj git push --change

    abbr -a jrb jj rebase
    abbr -a jrbt jj rebase --onto "'trunk()'"
    abbr -a jrbtb jj rebase --onto "'trunk()'" --branch

    abbr -a jrs jj restore
    abbr -a jrsi jj restore --interactive

    abbr -a jsh jj show
    abbr -a jshn jj show --no-patch
    abbr -a jshs jj show --stat

    abbr -a jsp jj split
    abbr -a jspf jj split --ignore-immutable

    abbr -a jsq jj squash
    abbr -a jsqf jj squash --ignore-immutable
    abbr -a jsqi jj squash --interactive

    abbr -a jst jj status

    abbr -a jw jj workspace
    abbr -a jwa jj workspace add
    abbr -a jwf jj workspace forget
    abbr -a jwl jj workspace list
    abbr -a jwr jj workspace remove
end

### Agents

if type -q npx
    function agent-skills-add
        for skill in \
            AminBlg/SimpleEnglish \
            blader/humanizer \
            bassuniz/explain-diff-html \
            dietrichgebert/ponytail

            npx skills add $skill --global --yes --agent universal
        end
    end

    function agent-skills-update
        npx skills update --global --yes
    end
end

### Atuin

if type -q atuin
    set -l atuin_init $__fish_cache_dir/atuin-init.fish
    if test (type -p atuin) -nt $atuin_init; or ! test -s $atuin_init
        atuin init fish --disable-up-arrow --disable-ai >$atuin_init
    end
    source $atuin_init
end

### Bat

if type -q bat
    # Use bat instead of cat by default
    abbr -a cat bat

    # Use bat to colorize help messages
    abbr -a help --set-cursor % --help 2>&1 '|' bat --plain --language help
    abbr -a --position anywhere -- -h "-h 2>&1 | bat --plain --language help"
    abbr -a --position anywhere -- --help "--help 2>&1 | bat --plain --language help"
end

### Dua

if type -q dua
    abbr -a du dua
end

### Fd

if type -q fd
    abbr -a fdh fd -HL
    abbr -a fdi fd -HIL
    set -gx LS_COLORS
end

### Fzf

# Set fd as the default source for fzf
set -gx FZF_DEFAULT_COMMAND "fd \
--hidden \
--follow \
--exclude .git \
--exclude .jj \
"

# Default fzf options
set -gx FZF_DEFAULT_OPTS " \
--bind=alt-p:preview-up,alt-n:preview-down \
--bind=ctrl-alt-p:preview-half-page-up,ctrl-alt-n:preview-half-page-down \
--bind=alt-up:preview-half-page-up,alt-down:preview-half-page-down \
--bind=ctrl-v:half-page-down,alt-v:half-page-up \
--bind=alt-a:select-all,ctrl-alt-a:deselect-all,alt-t:toggle-all \
"

# Paste selected files and directories onto the command line with [C-t]
set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND . \$dir

# Change directory with preview with [M-c]
set -gx FZF_ALT_C_COMMAND "fd \
--follow \
--type directory \
"
set -gx FZF_ALT_C_OPTS "--preview='tree -C {} | head -200'"

# Mimic the native shift-tab behavior
set -gx FZF_COMPLETION_OPTS --no-sort

if type -q fzf
    set -l fzf_init $__fish_cache_dir/fzf-init.fish
    if test (type -p fzf) -nt $fzf_init; or ! test -s $fzf_init
        fzf --fish >$fzf_init
    end
    FZF_CTRL_R_COMMAND= source $fzf_init
end

### Eza

if type -q eza
    alias ls "eza --group-directories-first --time-style relative --icons always"
    abbr -a ll ls --long
    abbr -a la ls --long --almost-all
    abbr -a l ls --long --almost-all --git
else
    alias ls "ls --group-directories-first"
    abbr -a ll ls -l
    abbr -a la ls -l --almost-all
end

### Kitty

if type -q kitty
    # Ensures that terminfo is uploaded
    abbr -a ssh kitty +kitten ssh

    # Nicer scp/rsync
    abbr -a transfer kitty +kitten transfer
end

### Ripgrep

if type -q rg
    # Grep with syntax highlighting
    abbr -a rgd --set-cursor rg --json --context=3 % '|' delta
end

### Rsync

set -l rsync_cp rsync --archive --compress -hhh --info=progress2
abbr -a cpv $rsync_cp
abbr -a rsync-cp $rsync_cp
abbr -a rsync-mv $rsync_cp --remove-source-files
abbr -a rsync-update $rsync_cp --update
abbr -a rsync-sync $rsync_cp --update --delete

### Serie

if type -q serie
    bind alt-g 'serie --max-count 200'
end

### SSH

# Start SSH agent if needed
set -l ssh_agent_env $XDG_RUNTIME_DIR/ssh-agent.fish

ssh-add -l &>/dev/null
if test $status -eq 2
    if test -r $ssh_agent_env
        source $ssh_agent_env >/dev/null
    end

    ssh-add -l &>/dev/null
    if test $status -eq 2
        ssh-agent -c -a $XDG_RUNTIME_DIR/ssh_agent >$ssh_agent_env
        and source $ssh_agent_env >/dev/null
    end
end

# Add SSH key
ssh-add -l | grep -q (ssh-keygen -lf $HOME/.ssh/id_rsa | awk '{print $2}')
or ssh-add

function ssh-copy-terminfo -d "Copy current terminfo entry to the given host"
    infocmp -x | ssh $argv 'tic -x -o "$HOME/.terminfo" /dev/stdin'
end

function ssh-copy-lessenv -d "Copy less settings to the given host"
    echo '
        case "${SHELL##*/}" in
            bash)     rc="$HOME/.bashrc" ;;
            zsh)      rc="${ZDOTDIR:-$HOME}/.zshrc" ;;
            sh|dash|ash|ksh) rc="$HOME/.profile" ;;
            *)
                echo "Unsupported shell: $SHELL" >&2
                exit 1
                ;;
        esac

        line="export LESS=\"-iMRswXz-4#5\""
        grep -qxF "$line" "$rc" 2>/dev/null ||
            printf "\n%s\n" "$line" >> "$rc"
    ' | ssh $argv 'sh -s'
end

### Stormcloud

function __pr-fetch-git -d "Download selected branch into new git worktree"
    set -f branch $argv[1]
    set -f root (path dirname (git rev-parse \
        --path-format=absolute \
        --git-common-dir))
    set -f project (path basename $root)
    set -f suffix (string replace -a "/" "_" -- $branch)
    set -f dest $root/../$project-$suffix
    git fetch origin $branch
    and git worktree add $dest $branch
    and cd $dest
end

function __pr-fetch-jj -d "Download selected branch into new jujutsu workspace"
    set -f branch $argv[1]
    set -f root (jj workspace root --name default)
    set -f project (path basename $root)
    set -f suffix (string replace -a "/" "_" -- $branch)
    set -f dest $root/../$project-$suffix
    jj git fetch --remote origin --branch $branch
    and jj workspace add --name $branch -r $branch@origin $dest
    and cd $dest
end

function __pr-remove-git -d "Remove git worktree used by pr-fetch"
    set -f branch $argv[1]
    set -f root (git rev-parse --show-toplevel)
    set -f project (path basename $root)
    set -f suffix (string replace -a "/" "_" -- $branch)
    set -f worktree (git worktree list | grep $branch | awk '{print $1}')
    git worktree remove -f $worktree
    or git worktree prune
end

function __pr-remove-jj -d "Remove jujutsu workspace used by pr-fetch"
    set -f branch $argv[1]
    jj workspace remove $branch
    or jj workspace forget $branch
end

function pr-fetch -d "Download selected branch"
    if not set -q argv[1]
        echo "usage: pr-fetch <branch>" >&2
        return 1
    end
    set -f branch $argv[1]
    if jj root >/dev/null 2>&1
        __pr-fetch-jj $branch
    else if git rev-parse --show-toplevel >/dev/null 2>&1
        __pr-fetch-git $branch
    else
        echo "pr-fetch: not in a git or jj repository" >&2
        return 1
    end
end

function pr-remove -d "Remove previously downloaded branch"
    if not set -q argv[1]
        echo "usage: pr-remove <branch>" >&2
        return 1
    end
    set -f branch $argv[1]
    if jj root >/dev/null 2>&1
        __pr-remove-jj $branch
    else if git rev-parse --show-toplevel >/dev/null 2>&1
        __pr-remove-git $branch
    else
        echo "pr-remove: not in a git or jj repository" >&2
        return 1
    end
end

function ew-devenv-start -d "Start dev container"
    if not set -q argv[1]
        set -f alsi latest
    else
        set -f alsi $argv[1]
    end
    docker container stop ew-devenv-$alsi 2>/dev/null || true
    docker container rm ew-devenv-$alsi 2>/dev/null || true
    docker run \
        --name ew-devenv-$alsi \
        --detach \
        --init \
        --tty \
        --mount type=bind,src=$SSH_AUTH_SOCK,target=$SSH_AUTH_SOCK \
        --mount type=bind,src=$HOME/Projects,target=$HOME/Projects \
        --env SSH_AUTH_SOCK \
        --network host \
        --hostname ew-devenv-$alsi \
        ew-devenv:$alsi
end

function ew-devenv-shell -d "Attach to dev container"
    if not set -q argv[1]
        set -f alsi latest
    else
        set -f alsi $argv[1]
    end
    docker exec \
        --interactive \
        --tty \
        ew-devenv-$alsi \
        $SHELL -l
end

function __ew-ensure-install-dir --argument-names dir
    if test -e "$dir"; and not test -d "$dir"
        printf 'Not a directory: %s\n' $dir >&2
        return 1
    end
    test -O "$dir"; and return 0

    if not test -e "$dir"
        sudo mkdir -- $dir; or return 1
    end
    sudo chown -- (id -u) $dir
end

function __ew-install-lfs-artifact --argument-names git_url branch name dest
    set -f archive $name-$BUILD_OS.tar.gz
    set -f tmp (mktemp -d --tmpdir ew-$name.XXXXXX); or return 1

    git -C $tmp init -q
    and git -C $tmp remote add origin $git_url
    and begin
        git archive --remote=$git_url $branch $archive \
            | tar -xO \
            | git -C $tmp lfs smudge $archive \
            | tar -C $tmp -zx
        not string match -qv 0 -- $pipestatus
    end
    and __ew-ensure-install-dir $dest
    and find -H $dest -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
    and make -C $tmp/$name-$BUILD_OS install DESTDIR=$dest
    set -f ret $status

    rm -rf -- $tmp
    if test $ret -ne 0
        printf 'Failed to install %s (%s) into %s\n' $archive $branch $dest >&2
    end
    return $ret
end

function ew-update-v8 -d "Update or install v8 and libc++"
    if not set -q BUILD_OS[1]
        echo 'BUILD_OS is not set' >&2
        return 1
    end

    set -f git_url ssh://git@git.source.akamai.com:7999/sources/stormcloud_v8.git
    set -f branch master
    set -q argv[1]; and set -f branch $argv[1]

    __ew-install-lfs-artifact $git_url $branch v8 /opt/v8
    and __ew-install-lfs-artifact $git_url $branch libc++ /opt/libc++
end

function ew-unexpire-release -d "Un-expire selected label"
    if not set -q argv[1]
        set -f ghost_ip $GHOST_IP
    else
        set -f ghost_ip $argv[1]
    end

    set -f release (ssh root@$ghost_ip grep INSTALLVERS /a/etc/install.conf | awk -F= '{print $2}')
    ssh root@kdc.shared.qa.akamai.com /a/bin/k3c unexpire audit_data_essl $release 1
    ssh root@kdc.shared.qa.akamai.com /a/bin/k3c unexpire kdc_content essl $release
end

abbr -a cb cargo build --package
abbr -a cc cargo check --package
abbr -a cdoc cargo doc --no-deps --document-private-items --open --package
abbr -a ct cargo nextest run --lib --package
abbr -a ctp cargo nextest run --package
abbr -a ctr cargo nextest run --rerun latest --retries 0
abbr -a ctw cargo nextest run --workspace
abbr -a cf cargo +nightly fmt
abbr -a cv LD_LIBRARY_PATH=/opt/openssl/lib cargo xtask coverage --html -- cargo test --package
abbr -a xb cross build --target-dir target --profile deploy --package
abbr -a xc cross check --target-dir target --profile deploy --package

abbr -a pf pr-fetch
abbr -a pr pr-remove

# sql2 with configured networks
abbr -a esql2 sql2 -q essl.lighthouse.query.akadns.net
abbr -a fsql2 sql2 -q freeflow.lighthouse.query.akadns.net

### Yazi

if type -q yazi
    function y --wraps yazi -d "Start Yazi but change CWD after exit"
        set tmp (mktemp -t "yazi-cwd.XXXXXX")
        yazi $argv --cwd-file="$tmp"
        if set cwd (command cat -- $tmp); and test -n "$cwd"; and test $cwd != $PWD
            builtin cd -- $cwd
        end
        command rm -f -- $tmp
        commandline --function repaint
    end

    bind ctrl-o y
end

### Zoxide

if type -q zoxide
    set -l zoxide_init $__fish_cache_dir/zoxide-init.fish
    if test (type -p zoxide) -nt $zoxide_init; or ! test -s $zoxide_init
        zoxide init fish --cmd cd --hook prompt >$zoxide_init
    end
    source $zoxide_init
end

### Starship

if type -q starship
    set -l starship_init $__fish_cache_dir/starship-init.fish
    if test (type -p starship) -nt $starship_init; or ! test -s $starship_init
        starship init fish --print-full-init >$starship_init
    end
    source $starship_init
end

# Local Variables:
# outline-regexp: "##+ "
# End:
