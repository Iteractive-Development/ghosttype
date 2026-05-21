cask "ghosttype" do
  version "latest"
  desc "AI-powered inline code completion for macOS — local inference, zero latency"
  homepage "https://github.com/Iteractive-Development/ghosttype"
  url "https://github.com/Iteractive-Development/ghosttype/releases/latest/download/GhostType-v#{version}.dmg"
  sha256 :no_check

  # This will be updated by the release workflow to pin to specific versions:
  # version "0.1.0"
  # sha256 "..."
  # url "https://github.com/Iteractive-Development/ghosttype/releases/download/v0.1.0/GhostType-v0.1.0.dmg"

  depends_on macos: ">= :sonoma"

  app "GhostType.app"

  zap trash: [
    "~/Library/Application Support/ghosttype",
    "~/Library/Caches/dev.iteractive.ghosttype",
    "~/Library/Preferences/dev.iteractive.ghosttype.plist",
  ]

  caveats <<~EOS
    GhostType requires Accessibility and Input Monitoring permissions.

    After installing:
      1. Launch GhostType from Applications
      2. Open System Settings → Privacy & Security → Accessibility
      3. Enable GhostType
      4. Open System Settings → Privacy & Security → Input Monitoring
      5. Enable GhostType

    The onboarding wizard will guide you through these steps on first launch.
  EOS
end
