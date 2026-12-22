set -e

# This script should be idempotent, and should succeed even if it’s already been
# run.

log() {
	echo "$1" 2>&1
}

# The labels of the LaunchAgents to install. Each has a corresponding
# LaunchAgents/<label>.plist in this repo.
launch_agent_labels=(com.forooghian.ssh-add-keychain)

is_home() {
	local env
	env=$(cat ~/.dotfiles_env)
	[[ "$env" == "home" || "$env" == "all" ]]
}

is_work() {
	local env
	env=$(cat ~/.dotfiles_env)
	[[ "$env" == "work" || "$env" == "all" ]]
}

set_up_homebrew() {
	if which brew >/dev/null; then
		log "Homebrew is already installed."
	else
		log "Installing Homebrew."

		/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
	fi

	eval "$(/opt/homebrew/bin/brew shellenv)"
}

install_rosetta() {
	softwareupdate --install-rosetta --agree-to-license
}

install_homebrew_packages() {
	pushd .

	cd ~/dotfiles
	log "Installing Homebrew packages."
	brew bundle --verbose

	popd
}

get_dotfiles() {
	if [[ -e ~/dotfiles ]]; then
		log "~/dotfiles already exists."
	else
		pushd .

		cd ~
		log "Cloning dotfiles."
		git clone https://github.com/lawrence-forooghian/dotfiles.git

		popd
	fi
}

install_config_files() {
	pushd .

	log "Installing config files."

	cd ~

	for i in .tmux.conf .vim .zsh_profile .zshrc .zprofile .inputrc .ackrc .gitconfig .hammerspoon .tool-versions .asdfrc; do
		if [[ -e $i ]]; then
			log "~/$i already exists."
		else
			log "Creating symlink ~/$i."
			ln -s dotfiles/$i $i
		fi
	done

	if [[ -e .ssh ]]; then
		log "~/.ssh already exists."
	else
		log "Creating ~/.ssh."
		mkdir .ssh
	fi

	cd .ssh

	if [[ -e config ]]; then
		log "~/.ssh/config already exists."
	else
		log "Creating symlink ~/.ssh/config."
		ln -s ../dotfiles/ssh_config config
	fi

	cd ~

	if [[ -e .config ]]; then
		log "~/.config already exists."
	else
		log "Creating ~/.config."
		mkdir .config
	fi

	cd .config

	if [[ -e nvim ]]; then
		log "~/.config/nvim already exists."
	else
		log "Creating symlink ~/.config/nvim."
		ln -s ../dotfiles/nvim nvim
	fi

	cd ~

	# Each agent looks for global instructions in its own location, so link
	# agents/AGENTS.md into each of them.
	for link in .claude/CLAUDE.md .copilot/copilot-instructions.md .codex/AGENTS.md; do
		dir=$(dirname $link)
		if [[ ! -e $dir ]]; then
			log "Creating ~/$dir."
			mkdir $dir
		fi

		if [[ -e $link ]]; then
			log "~/$link already exists."
		else
			log "Creating symlink ~/$link."
			ln -s ../dotfiles/agents/AGENTS.md $link
		fi
	done

#	cd .claude
#
#	for i in settings.json; do
#		if [[ -e $i ]]; then
#			log "~/.claude/$i already exists."
#		else
#			log "Creating symlink ~/.claude/$i."
#			ln -s ../dotfiles/claude/$i $i
#		fi
#	done

	cd ~

	if [[ -e Library/LaunchAgents ]]; then
		log "~/Library/LaunchAgents already exists."
	else
		log "Creating ~/Library/LaunchAgents."
		mkdir Library/LaunchAgents
	fi

	cd Library/LaunchAgents

	for label in "${launch_agent_labels[@]}"; do
		i=$label.plist
		if [[ -e $i ]]; then
			log "~/Library/LaunchAgents/$i already exists."
		else
			log "Creating symlink ~/Library/LaunchAgents/$i."
			ln -s ../../dotfiles/LaunchAgents/$i $i
		fi
	done

	cd ~

	if [[ -e Library/KeyBindings ]]; then
		log "~/Library/KeyBindings already exists."
	else
		log "Creating ~/Library/KeyBindings."
		mkdir Library/KeyBindings
	fi

	# Makes Option-Space insert a regular space rather than a non-breaking one — these are annoying because they sometimes cause a non-breaking space to be inserting after doing e.g. Option-3 to insert a Markdown heading and then typing a space.
	# https://superuser.com/a/142573
	if [[ -e Library/KeyBindings/DefaultKeyBinding.dict ]]; then
		log "~/Library/KeyBindings/DefaultKeyBinding.dict already exists."
	else
		log "Creating symlink ~/Library/KeyBindings/DefaultKeyBinding.dict."
		ln -s ../../dotfiles/KeyBindings/DefaultKeyBinding.dict Library/KeyBindings/DefaultKeyBinding.dict
	fi

	cd ~

	popd
}

# Loads the LaunchAgents that install_config_files symlinked into
# ~/Library/LaunchAgents, so that they take effect without needing to log out
# and back in. (launchd loads them itself at each subsequent login.)
load_launch_agents() {
	local domain
	domain="gui/$(id -u)"

	for label in "${launch_agent_labels[@]}"; do
		if launchctl print "$domain/$label" >/dev/null 2>&1; then
			log "LaunchAgent $label is already loaded."
		else
			log "Loading LaunchAgent $label."
			launchctl bootstrap "$domain" ~/Library/LaunchAgents/$label.plist
		fi
	done
}

set_up_asdf() {
	export ASDF_DATA_DIR="$HOME/.asdf"
	export PATH="$ASDF_DATA_DIR/shims:$PATH"

	for plugin in nodejs ruby; do
		if asdf plugin list 2>/dev/null | grep -q "\\b${plugin}\\b"; then
			log "asdf plugin ${plugin} is already installed."
		else
			log "Installing asdf plugin ${plugin}."
			asdf plugin add $plugin
		fi
	done

	log "Installing asdf tool versions from ~/.tool-versions."
	asdf install
}

set_up_node() {
	for package in wait-on npm-merge-driver; do
		log "Globally installing NPM package $package."
		npm install --location=global $package
	done
}

set_up_dotfiles_ruby() {
	pushd .

	log "Setting up dotfiles's Ruby version and gems."
	cd ~/dotfiles

	bundle install
	asdf reshim ruby

	popd
}

set_up_git_update_messages() {
	pushd .

	if [[ -e ~/code/personal/git-update-messages ]]; then
		log "~/code/personal/git-update-messages already exists."
	else
		mkdir -p ~/code/personal
		cd ~/code/personal
		log "Cloning git-update-messages."
		# We clone with HTTPS because SSH key might not have been set up yet.
		git clone https://github.com/lawrence-forooghian/git-update-messages.git
	fi

	log "Setting up git-update-messages's Ruby version and gems."
	cd ~/code/personal/git-update-messages
	asdf install
	bundle install

	popd
}

create_local_gitconfig() {
	if [[ -e ~/.gitconfig_local ]]; then
		log "~/.gitconfig_local already exists."
	else
		log "What email address should be used for creating Git commits?"
		read git_email_address

		# https://stackoverflow.com/a/17093489
		tee ~/.gitconfig_local <<GITCONFIG
[user]
	email = ${git_email_address}
GITCONFIG

		log "Created ~/.gitconfig_local."
	fi
}

change_shell() {
	# https://stackoverflow.com/a/16375583
	current_shell=$(dscl . -read /Users/$USER UserShell)

	if [[ $current_shell == "UserShell: /bin/zsh" ]]; then
		log "User’s current default shell is already zsh."
	else
		log "Setting default shell to zsh."
		chsh -s /bin/zsh
	fi
}

install_xcode() {
	if [[ $(xcodes installed | wc -l) -eq 0 ]]; then
		log "Installing latest release version of Xcode."
		xcodes install --latest --experimental-unxip
		# TODO do we need to do xcode-select?
	else
		log "Xcode is already installed."
	fi
}

create_dotfiles_env() {
	if [[ -e ~/.dotfiles_env ]]; then
		log "~/.dotfiles_env already exists."
	else
		log "What should be used for the DOTFILES_ENV? (all, home, work)"
		read dotfiles_env

		printf $dotfiles_env > ~/.dotfiles_env

		log "Created ~/.dotfiles_env."
	fi
}

launch_hammerspoon() {
	if pgrep Hammerspoon; then
		log "Hammerspoon is already running."
	else
		open -a Hammerspoon
		log "Launched Hammerspoon."
	fi
}

install_python_version_for_icloud_photos_downloader() {
	eval "$(pyenv init --path)"

	python_version="3.10.5"
	# We do this check since replying no to the below makes it exit with 1:
    # pyenv: /Users/lawrence/.pyenv/versions/3.10.5 already exists
    # continue with installation? (y/N)
	if pyenv versions | grep $python_version; then
		log "Python version ${python_version} is already installed."
	else
		log "Installing Python version ${python_version}."
		pyenv install $python_version
	fi

	pyenv global $python_version
	pyenv rehash
}

install_icloud_photos_downloader() {
	package_name="icloudpd"
	log "Installing Python package ${package_name}."
	pip install ${package_name}
}

# First we install Homebrew, which gives us the developer tools and Git.
set_up_homebrew
install_rosetta
get_dotfiles
create_dotfiles_env
install_homebrew_packages
install_config_files
load_launch_agents
set_up_asdf
set_up_node
set_up_dotfiles_ruby
set_up_git_update_messages
create_local_gitconfig
change_shell
if is_home; then
    install_xcode
fi
launch_hammerspoon
if is_home; then
	install_python_version_for_icloud_photos_downloader
	install_icloud_photos_downloader
fi

# There used to be a set_up_vim step here that installed vim-plug plugins
# synchronously. After switching to Neovim + lazy.nvim, plugins (and LSP
# servers via mason.nvim) are installed asynchronously on first startup.
# This means Vim stuff won't be fully set up when this script finishes —
# it'll install on the first Neovim launch. That's fine; we'll live with
# it for now.

echo "Now follow the steps in the additional_steps file."
