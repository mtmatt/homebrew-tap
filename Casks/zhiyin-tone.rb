cask "zhiyin-tone" do
  version "1.0.0"
  sha256 "d51eb19c6b61c949b934c393cc5682ce9548aa12acba3f56d8431b2cae80c81e"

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
