cask "thylia-bridge" do
  version "1.0.0"
  sha256 "823d349ce5966371c3915657fb4b454a14b3c50903b62cbe667b3be4f6a89e29"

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
