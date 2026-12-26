cask "zhiyin" do
  version "0.3.1"
  sha256 "7ba041fc198bba32a68cd79511f2b64a9e48bc6c557e8cb8560f86ec884aa047"

  url "https://github.com/mtmatt/zhiyin/releases/download/v#{version}/Zhiyin-#{version}.pkg"
  name "Zhiyin"
  name "知音"
  desc "Zhuyin input method with candidates ranked by an on-device language model"
  homepage "https://github.com/mtmatt/zhiyin"

  # The repository also publishes runtime data bundles (data-v1, data-v2, ...)
  # as releases, so match only the app's version tags.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  pkg "Zhiyin-#{version}.pkg"

  # launchctl: the login agent that runs the ranking daemon, and the one-shot
  #   job that registers 知音 after an install.
  # signal: the input method. Homebrew skips signal: during brew upgrade unless
  #   on_upgrade: names it; without it, the input method could start a daemon
  #   from the old app while the old app is being removed.
  # script: the ranking daemon, including one the input method started itself
  #   rather than launchd. Like the package's uninstall.sh, it waits up to 5 s
  #   while the daemon saves the learned words.
  # delete: the app folder, in case pkgutil: leaves anything the receipt does
  #   not list, and the login agent's plist, which postinstall writes outside
  #   the receipt.
  # brew upgrade and brew reinstall run all of this before the new package
  # installs. The app is missing in between, so macOS drops 知音 from the input
  # sources (the gap that BundleOverwriteAction in the project's release/pkg.sh
  # avoids for a plain package update). The new package's postinstall adds 知音
  # back; on macOS 26 and later, System Settings asks the user to confirm.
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

  # Here rather than in uninstall, so that an upgrade keeps the Accessibility
  # permission. tccutil fails once macOS has forgotten the app; that must not
  # stop the files below from being trashed.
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
