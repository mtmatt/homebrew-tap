# mtmatt/homebrew-tap

[知音](https://github.com/mtmatt/zhiyin) 的 Homebrew tap。

## 安裝

```sh
brew install --cask mtmatt/tap/zhiyin
```

需要 Apple Silicon Mac、macOS 14 以上。

1. 新版 Homebrew 要先信任非官方 tap 的 cask 才能用。第一次安裝時會問要不要信任 `mtmatt/tap/zhiyin`，按 y。要用上面的完整名稱安裝；只打 `zhiyin` 不會問：還沒 tap 過 `mtmatt/tap` 時 Homebrew 找不到這個 cask，tap 過但還沒信任時會拒絕載入。信任之後只打 `zhiyin` 也可以，下面的更新與移除指令就是這樣用。沒有終端機可以回答時（例如在 CI 裡），可以先跑 `brew trust --cask mtmatt/tap/zhiyin`。
2. 安裝時會要求管理者密碼。
3. 裝好後大約十幾秒內，macOS 26 以上會打開「系統設定」請你確認加入「知音」（macOS 14、15 會直接加入）；「知音」已經在輸入方式裡的話就不會問。輸入方式裡沒有「知音」的話，到「系統設定 → 鍵盤 → 輸入方式 → 編輯… → ＋ → 繁體中文」選取「知音」並加入。

## 更新與移除

```sh
brew upgrade --cask zhiyin
brew uninstall --cask zhiyin
```

1. `brew upgrade`（和 `brew reinstall`）會先移除舊版再裝新版，中間 macOS 會把「知音」從輸入方式拿掉。新版裝好後會自動加回，macOS 26 以上會打開「系統設定」請你確認。
2. `brew uninstall` 會留下學到的詞和設定（`~/Library/Application Support/Zhiyin`），之後重裝還在。加上 `--zap` 會把它們一起移到垃圾桶，並收回輔助使用（Accessibility）權限。
3. 移除後如果輸入法選單裡還看得到「知音」，到「系統設定」把它刪掉，或登出再登入。
