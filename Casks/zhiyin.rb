cask "zhiyin" do
  version "0.8.0"
  sha256 "97cbb842ad87fe94a27296e0355d83081111508e08479d2e4efa1387b30f4fdd"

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

  # launchctl: unload the login agent and post-install registration job.
  # signal: stop the input method process (including on upgrade via on_upgrade:).
  # early_script: gracefully stop zhiyind as the current user so learned words save.
  # script (sudo): during `brew upgrade` / `brew reinstall`, leave
  #   /Library/Input Methods/Zhiyin.app in place so the incoming .pkg overwrites
  #   it atomically (BundleOverwriteAction="") with zero gap — otherwise macOS
  #   HIToolbox drops the input source when the bundle vanishes between uninstall
  #   and install. On actual `brew uninstall`, remove the bundle, LaunchAgent
  #   plist, and pkg receipt cleanly.
  uninstall launchctl:    [
              "org.zhiyin.engine.app",
              "org.zhiyin.register",
            ],
            signal:       [["TERM", "org.zhiyin.inputmethod.Zhiyin"]],
            on_upgrade:   :signal,
            early_script: {
              executable:   "/bin/sh",
              args:         [
                "-c",
                'pkill -TERM -u "$(id -u)" -f "$1" || exit 0; ' \
                "for _ in 1 2 3 4 5 6 7 8 9 10; do " \
                'pgrep -u "$(id -u)" -f "$1" >/dev/null || exit 0; sleep 0.5; done',
                "zhiyin-stop",
                'Zhiyin\.app/Contents/Resources/engine/ime/server\.py',
              ],
              must_succeed: false,
            },
            script:       {
              executable:   "/bin/sh",
              args:         [
                "-c",
                'pid=$PPID; is_upgrade=0; ' \
                'for _ in 1 2 3 4 5 6; do ' \
                '  [ -n "$pid" ] && [ "$pid" -gt 1 ] || break; ' \
                '  cmdline="$(ps -o args= -p "$pid" 2>/dev/null || true)"; ' \
                '  case "$cmdline" in ' \
                '    *"/brew.rb"*) ' \
                '      case "$cmdline" in *" upgrade"*|*" reinstall"*) is_upgrade=1 ;; esac; ' \
                '      break ;; ' \
                '  esac; ' \
                '  pid="$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d " ")"; ' \
                'done; ' \
                'if [ "$is_upgrade" -eq 1 ]; then exit 0; fi; ' \
                'rm -rf "/Library/Input Methods/Zhiyin.app" "/Library/LaunchAgents/org.zhiyin.engine.app.plist"; ' \
                'pkgutil --forget org.zhiyin.inputmethod.pkg >/dev/null 2>&1 || true',
                "zhiyin-uninstall",
              ],
              sudo:         true,
              must_succeed: false,
            }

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
