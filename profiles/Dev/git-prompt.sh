# Backup and refined copy of git-prompt.sh
# Date: 2026-08-10
# Original: c:\Program Files\Git\etc\profile.d\git-prompt.sh

# Changelog (resumo em português):
# - Substituí uso direto de `\w` que aparecia literal no prompt.
# - Criei `PS1_TEMPLATE` com placeholder `__PATH__` e `update_ps1_path()` para
#   inserir o caminho desejado no momento do prompt.
# - Tratei caminhos WSL (`//wsl.localhost/.../home/.../projects`) reconhecendo
#   ocorrências de `$HOME/projects` dentro de `PWD`.
# - Opção final: mostrar apenas a parte relativa a `projects/` (ex.: `vscode-settings`),
#   e fora de `projects` mostrar somente o nome do diretório atual.
# - Mantive a integração com `__git_ps1` quando disponível.

# Como usar
# - Sem admin: NAO sobrescreva /etc/profile.d/git-prompt.sh (dentro de
#   Program Files, exige permissao de admin no Windows).
# - O proprio script padrao do Git for Windows ja checa
#   ~/.config/git/git-prompt.sh (pasta do usuario, sem exigir admin) e faz
#   source dele antes de usar o prompt embutido (ver bloco abaixo, linha ~28).
#   Copie este arquivo para esse caminho:
#     cp profiles/Dev/git-prompt.sh ~/.config/git/git-prompt.sh
#   No Windows isso corresponde a C:\Users\<voce>\.config\git\git-prompt.sh

# Versão refinada do script (comentada):

if test -f /etc/profile.d/git-sdk.sh
then
	TITLEPREFIX=SDK-${MSYSTEM#MINGW}
else
	TITLEPREFIX=$MSYSTEM
fi

if test -f ~/.config/git/git-prompt.sh
then
	. ~/.config/git/git-prompt.sh
else
	PS1='\[\033]0;$TITLEPREFIX:$PWD\007\]' # set window title
	PS1="$PS1"'\n'                 # new line
	PS1="$PS1"'\[\033[32m\]'       # change to green
	# PS1="$PS1"'\u@\h '             # user@host<space>
	# ps1="$ps1"'\[\033[35m\]'       # change to purple
	# ps1="$ps1"'$msystem '          # show msystem
	PS1="$PS1"'\[\033[32m\]'      # change to green
	# show path relative to ~/projects when inside it
	# Build a PS1 template with a placeholder for the path
	PS1_TEMPLATE="$PS1"'__PATH__'
	update_ps1_path() {
		case "$PWD" in
			*"$HOME/projects"/*)
				RELPATH="${PWD#*"$HOME/projects/"}"
				[ -z "$RELPATH" ] && RELPATH="."
				# show only the path inside projects (e.g. "vscode-settings/sub")
				PTH="${RELPATH}"
				;;
			*"$HOME/projects")
				PTH="."
				;;
			*)
				# outside projects: show only current directory name
				PTH="$(basename "$PWD")"
				;;
		esac
		PS1="${PS1_TEMPLATE//__PATH__/$PTH}"
	}
	PROMPT_COMMAND="update_ps1_path"
	if test -n "$BASH_VERSION" && test -z "$WINELOADERNOEXEC"
	then
		GIT_EXEC_PATH="$(git --exec-path 2>/dev/null)"
		COMPLETION_PATH="${GIT_EXEC_PATH%/libexec/git-core}"
		COMPLETION_PATH="${COMPLETION_PATH%/lib/git-core}"
		COMPLETION_PATH="$COMPLETION_PATH/share/git/completion"
		if test -f "$COMPLETION_PATH/git-prompt.sh"
		then
			. "$COMPLETION_PATH/git-completion.bash"
			. "$COMPLETION_PATH/git-prompt.sh"
			PS1_TEMPLATE="$PS1_TEMPLATE"'\[\033[36m\]'  # change color to cyan
			PS1_TEMPLATE="$PS1_TEMPLATE"'`__git_ps1`'   # bash function
		fi
	fi
	PS1_TEMPLATE="$PS1_TEMPLATE"'\[\033[32m\]'
	PS1_TEMPLATE="$PS1_TEMPLATE"'\n'                 # new line
	PS1_TEMPLATE="$PS1_TEMPLATE"'> '                 # prompt: always >
	PS1_TEMPLATE="$PS1_TEMPLATE"'\[\033[0m\]'       # change to white

fi

MSYS2_PS1="$PS1"               # for detection by MSYS2 SDK's bash.basrc

# Evaluate all user-specific Bash completion scripts (if any)
if test -n "$BASH_VERSION" && test -z "$WINELOADERNOEXEC"
then
	for c in "$HOME"/bash_completion.d/*.bash
	do
		# Handle absence of any scripts (or the folder) gracefully
		test ! -f "$c" ||
		. "$c"
	done
fi

# Prevents command completion if line is empty or only has whitespace
# Can be overriden by adding the following to your .bashrc file.
# shopt -u no_empty_cmd_completion
if test -n "$BASH_VERSION"
then
	shopt -s no_empty_cmd_completion
fi
