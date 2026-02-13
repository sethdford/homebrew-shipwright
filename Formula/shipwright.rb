class Shipwright < Formula
  desc "Orchestrate autonomous Claude Code agent teams in tmux"
  homepage "https://github.com/sethdford/shipwright"
  version "1.10.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sethdford/shipwright/releases/download/v1.10.0/shipwright-darwin-arm64.tar.gz"
      sha256 "6f1f8b9de3728df60a8fb47e960ba92a04a784ca82fa5cbbc534aa5dccd810a8"
    else
      url "https://github.com/sethdford/shipwright/releases/download/v1.10.0/shipwright-darwin-x86_64.tar.gz"
      sha256 "6f1f8b9de3728df60a8fb47e960ba92a04a784ca82fa5cbbc534aa5dccd810a8"
    end
  end

  on_linux do
    url "https://github.com/sethdford/shipwright/releases/download/v1.10.0/shipwright-linux-x86_64.tar.gz"
    sha256 "6f1f8b9de3728df60a8fb47e960ba92a04a784ca82fa5cbbc534aa5dccd810a8"
  end

  depends_on "bash"
  depends_on "jq"
  depends_on "tmux"

  def install
    # Install all scripts
    libexec.install Dir["scripts/*"]
    libexec.install Dir["templates"]
    libexec.install Dir["tmux"]

    # Install .claude agents and hooks
    (libexec/".claude").install Dir[".claude/agents"] if Dir.exist?(".claude/agents")
    (libexec/".claude").install Dir[".claude/hooks"] if Dir.exist?(".claude/hooks")

    # Create wrapper that sets up the environment
    (bin/"shipwright").write <<~EOS
      #!/usr/bin/env bash
      export SHIPWRIGHT_HOME="#{libexec}"
      exec "#{libexec}/sw" "$@"
    EOS

    (bin/"sw").write <<~EOS
      #!/usr/bin/env bash
      export SHIPWRIGHT_HOME="#{libexec}"
      exec "#{libexec}/sw" "$@"
    EOS

    (bin/"cct").write <<~EOS
      #!/usr/bin/env bash
      export SHIPWRIGHT_HOME="#{libexec}"
      exec "#{libexec}/sw" "$@"
    EOS

    # Install completions if present
    bash_completion.install Dir["completions/*.bash"] if Dir.exist?("completions")
    zsh_completion.install Dir["completions/_*"] if Dir.exist?("completions")
  end

  test do
    assert_match "shipwright", shell_output("#{bin}/shipwright --version 2>&1", 0)
  end
end
