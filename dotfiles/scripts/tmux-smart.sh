#!/usr/bin/env bash
# Smart tmux session manager for st
# Creates new sessions with unique names or attaches to existing ones

# If not in tmux and tmux is available
if [ -z "$TMUX" ]; then
  # Get list of existing sessions
  session_count=$(tmux list-sessions 2>/dev/null | wc -l)

  # If no sessions exist, create the first one
  if [ "$session_count" -eq 0 ]; then
    exec tmux new-session -s "main"
  else
    # Create a new detached session with unique name
    session_name="term-$$"
    exec tmux new-session -s "$session_name"
  fi
fi

# If already in tmux, just start the shell
exec "$SHELL"
