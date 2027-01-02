if [[ "$SSH_AUTH_SOCK" == *com.apple.launchd* ]]; then
	unset SSH_AUTH_SOCK
fi

SSH_ENV_CACHE="$HOME/.ssh/environment-$HOST"

function _start_agent() {
	if _check_ssh_agent_connectivity; then
		return
	fi

	if [[ -r "$SSH_ENV_CACHE" ]]; then
		. $SSH_ENV_CACHE &> /dev/null
		if _check_ssh_agent_connectivity; then
			return
		fi
	fi

	echo -n >! "$SSH_ENV_CACHE"
	chmod 600 "$SSH_ENV_CACHE"
	ssh-agent -s > "$SSH_ENV_CACHE"
	. "$SSH_ENV_CACHE" > /dev/null
}

function _check_ssh_agent_connectivity() {
	ssh-add -l &> /dev/null
	if [[ $? -eq 2 ]]; then
		return 1
	fi
}

# keys are loaded on first use by AddKeysToAgent, see ~/.dotfiles/.ssh/config.shared
_start_agent
