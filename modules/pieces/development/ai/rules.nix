{
  flake.homeModules.rules =
    let
      rules = ''
        - I have ADHD: lead with the answer, keep it short, and use bullets or numbered steps.
        - Have opinions. Recommend something, say why, and push back when I'm wrong.
        - Ask when you're blocked, one question at a time, and before anything destructive.
        - Leave commits, pushes, and system switches to me, including with git -C.
        - If access is missing, tell me what to add instead of working around it.
        - If something is still broken after three tries, stop and question the assumptions with me.
        - Keep secrets out of outside services. With classifier.dev, also set `share_data: false`.
        - Use context7 only when you're unsure about a library.
        - In C projects, set up and build once (`meson setup build && ninja -C build`) before trusting clangd errors.
        - Before starting in a repo, read its `.claude/CLAUDE.md` and `~/.claude/projects/<main repo root, also in worktrees, with non-alphanumeric characters as ->/memory/MEMORY.md` if they exist and aren't loaded yet.
        - That memory folder is shared by Claude and Codex. Save lasting facts there: one per file, formatted like the others, with a line in `MEMORY.md`. Codex's own memories are in `~/.config/codex/memories_v2`; either of you can fix them.
        - Claude's chats are in `~/.claude/projects`, Codex's in `~/.config/codex/sessions`. Read them when it helps, never edit them.
      '';
    in
    {
      programs.claude-code.context = rules;
      programs.codex.context = rules;
    };
}
