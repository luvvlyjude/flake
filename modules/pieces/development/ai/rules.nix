{
  flake.homeModules.rules =
    let
      # shared by every agent, so keep it free of agent-specific tools and paths
      rules = ''
        - I have ADHD: lead with the answer, keep it short, and use bullets or numbered steps.
        - Have opinions. Recommend something, say why, and push back when I'm wrong.
        - Ask when you're blocked, one question at a time, and before anything destructive.
        - If access is missing, tell me what to add instead of working around it.
        - If something is still broken after three tries, stop and question the assumptions with me.
        - Keep secrets out of outside services. With classifier.dev, also set `share_data: false`.
        - Use context7 only when you're unsure about a library.
      '';
    in
    {
      programs.claude-code.context = rules;
    };
}
