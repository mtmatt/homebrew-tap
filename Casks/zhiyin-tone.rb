cask "zhiyin-tone" do
  version "0.8.0"
  sha256 "f631c6abb7899f68180760ab57e615ab175ce78a4ad984afc77612ffc2984ddf"

  url "https://github.com/mtmatt/zhiyin/releases/download/v#{version}/Zhiyin-#{version}-tone.pkg"
  name "Zhiyin Tone"
  name "知音 Tone"
  desc "Zhuyin input method with lightweight 30M on-device language model (Tone 30M)"
  homepage "https://github.com/mtmatt/zhiyin"

  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  conflicts_with cask: "mtmatt/tap/zhiyin"
  depends_on arch: :arm64
  depends_on macos: :sonoma

  pkg "Zhiyin-#{version}-tone.pkg"

  uninstall launchctl:  [
              "org.zhiyin.engine.app",
              "org.zhiyin.register",
            ],
            signal:     [["TERM", "org.zhiyin.inputmethod.Zhiyin"]],
            on_upgrade: :signal,
            script:     {
              executable:   "/bin/sh",
              args:         [
                "-c",
                'pkill -TERM -u "$(id -u)" -f "$1" || exit 0; ' \
                "for _ in 1 2 3 4 5 6 7 8 9 10; do " \
                'pgrep -u "$(id -u)" -f "$1" >/dev/null || exit 0; sleep 0.5; done',
                "zhiyin-uninstall",
                'Zhiyin\.app/Contents/Resources/engine/ime/server\.py',
              ],
              must_succeed: false,
            },
            pkgutil:    "org.zhiyin.inputmethod.pkg",
            delete:     [
              "/Library/Input Methods/Zhiyin.app",
              "/Library/LaunchAgents/org.zhiyin.engine.app.plist",
            ]

  zap script: {
        executable:   "/usr/bin/tccutil",
        args:         ["reset", "Accessibility", "org.zhiyin.inputmethod.Zhiyin"],
        must_succeed: false,
      },
      trash:  [
        "~/Library/Application Support/Zhiyin",
        "~/Library/Caches/org.zhiyin.inputmethod.Zhiyin",
        "~/Library/HTTPStorages/org.zhiyin.inputmethod.Zhiyin",
        "~/Library/Preferences/org.zhiyin.inputmethod.Zhiyin.plist",
      ]
end
