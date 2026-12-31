cask "zhiyin" do
  version "0.7.0"
  sha256 "eafe487262f6df70bafbb61f23d25ec6763518e25ba7e0400941eaf8e35c7485"

  url "https://github.com/mtmatt/zhiyin/releases/download/v#{version}/Zhiyin-#{version}-motif.pkg"
  name "Zhiyin"
  name "知音"
  desc "Zhuyin input method with candidates ranked by an on-device language model (Motif 0.1B)"
  homepage "https://github.com/mtmatt/zhiyin"

  # The repository also publishes runtime data bundles (data-v1, data-v2, ...)
  # as releases, so match only the app's version tags.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  conflicts_with cask: "mtmatt/tap/zhiyin-tone"
  depends_on arch: :arm64
  depends_on macos: :sonoma

  pkg "Zhiyin-#{version}-motif.pkg"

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
  #   the receipt (a backstop: the launchctl: step normally removes it).
  # brew upgrade and brew reinstall run all of this before the new package
  # installs, so the app is missing in between. In a brew upgrade on macOS
  # 27.2.1, 知音 stayed in AppleEnabledThirdPartyInputSources throughout; TIS
  # stopped listing it for about 13 s and listed it as enabled again once the
  # new files landed, so the register job found it enabled and did not prompt.
  # If macOS does drop 知音 in that gap (see the comment at
  # BundleOverwriteAction in the project's release/pkg.sh), the new package's
  # postinstall adds it back; on macOS 26 and later, System Settings asks the
  # user to confirm.
  # Unlike the package's uninstall.sh, these steps do not disable 知音
  # (Zhiyin --unregister), because they also run on every upgrade. On macOS
  # 27.2.1, brew uninstall left 知音 in AppleEnabledThirdPartyInputSources
  # although System Settings no longer listed it, so a reinstall brought it
  # back without a prompt.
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
