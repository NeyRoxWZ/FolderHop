# Homebrew cask, kept in the FolderHop repository itself (no separate tap repository):
#   brew tap neyroxwz/folderhop https://github.com/NeyRoxWZ/FolderHop
#   brew install --cask neyroxwz/folderhop/folderhop
# version and sha256 are updated by .github/workflows/release.yml at each release.
cask "folderhop" do
  version "0.1.1"
  sha256 "7f4641e35ae37199acb4d5cfe74c27fa0b92b59c0695b3bbd750f3644684174e"

  url "https://github.com/NeyRoxWZ/FolderHop/releases/download/v#{version}/FolderHop-#{version}.dmg"
  name "FolderHop"
  desc "Makes Save and Open dialogs jump to the right folder"
  homepage "https://github.com/NeyRoxWZ/FolderHop"

  auto_updates true
  depends_on macos: ">= :sonoma"

  app "FolderHop.app"

  zap trash: [
    "~/Library/Application Support/FolderHop",
    "~/Library/Preferences/com.neyroxwz.folderhop.plist",
  ]
end
