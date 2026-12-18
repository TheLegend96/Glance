cask "window-switcher" do
  version "1.1.3"
  sha256 "791a10ad56414b1289e5975bd89f26c834058640b0d89d8e42ec37b6a76984c7"

  url "https://github.com/TheLegend96/Glance/releases/download/v#{version}/WindowSwitcher.dmg"
  name "Glance"
  desc "A Mac utility tool for power users — capture, frame, and switch fast"
  homepage "https://github.com/TheLegend96/Glance"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sonoma"
  depends_on arch: :arm64

  app "WindowSwitcher.app"

  uninstall quit: "com.custom.windowswitcher"

  zap trash: [
    "~/Library/Preferences/com.custom.windowswitcher.plist",
  ]
end
