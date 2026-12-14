cask "thylia-bridge" do
  version "1.1.0"
  sha256 "ed5a40c95f4549df2550325cd72edf20ae1bb5720562038c46b0f3afc5b29e7b"

  url "https://thylia.com/bridge/ThyliaBridge-#{version}.dmg"
  name "Thylia Bridge"
  desc "Local agent companion for Thylia"
  homepage "https://thylia.com/bridge"

  livecheck do
    url "https://thylia.com/bridge/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  depends_on macos: :sonoma

  # SMAppService needs the installing user's Login Items context. Homebrew 7's
  # sandboxed postflight_steps cannot register the job (ENOTCONN).
  installer script: {
    executable: "Thylia Bridge.app/Contents/MacOS/ThyliaBridge",
    args:       ["--install", appdir.to_s],
    sudo:       false,
  }

  uninstall quit:   "com.thylia.bridge",
            script: {
              executable: "#{appdir}/Thylia Bridge.app/Contents/MacOS/ThyliaBridge",
              args:       ["--unregister-agent", "--remove-app"],
              sudo:       false,
            },
            delete: "#{appdir}/Thylia Bridge.app"

  # Removing the plist alone can leave a cached Disable on immediate reinstall.
  zap script: {
        executable:   "/usr/bin/defaults",
        args:         ["delete", "com.thylia.bridge"],
        sudo:         false,
        must_succeed: false,
      },
      trash:  [
        "~/Library/Application Support/com.thylia.bridge",
        "~/Library/Caches/com.thylia.bridge",
      ]
end
