cask "xee-classic" do
  version "0.3.3"
  sha256 "6d2b8b307ea27a86b2215f43e099f9540b1a98363cb75a17333605d3f16f3b50"

  url "https://github.com/Metal-Snake/xee-classic/releases/download/v#{version}/Xee-Classic-#{version}.zip"
  name "Xee Classic"
  desc "Image viewer and browser for folders and archives"
  homepage "https://github.com/Metal-Snake/xee-classic"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :monterey

  app "Xee Classic.app"

  # The app is only ad-hoc signed and not notarized, so Gatekeeper would block it.
  # The README tells users who download the zip to run the same command by hand.
  postflight_steps do
    run "/usr/bin/xattr",
        args:           ["-dr", "com.apple.quarantine", "{{appdir}}/Xee Classic.app"],
        writable_paths: ["Xee Classic.app"],
        writable_base:  :appdir
  end

  uninstall quit: "cx.c3.xee"

  # cx.c3.xee is the preferences domain of every Xee 2 release, so --zap also removes
  # settings left by older versions.
  zap trash: [
    "~/Library/Caches/cx.c3.xee",
    "~/Library/Preferences/cx.c3.xee.plist",
    "~/Library/Saved Application State/cx.c3.xee.savedState",
  ]
end
