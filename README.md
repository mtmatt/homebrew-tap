# mtmatt/homebrew-tap

[知音](https://github.com/mtmatt/zhiyin) 的 Homebrew tap。

## 安裝

```sh
# 主力高準度版（Zhiyin-2.1-Motif-0.1B）
brew install --cask mtmatt/tap/zhiyin

# 或輕量低延遲版（Zhiyin-2.1-Tone-30M，與 zhiyin 互斥）
brew install --cask mtmatt/tap/zhiyin-tone
```

需要 Apple Silicon Mac、macOS 14 以上。

1. 新版 Homebrew 要先信任非官方 tap 的 cask 才能用。第一次安裝時會問要不要信任 `mtmatt/tap/zhiyin`（或 `mtmatt/tap/zhiyin-tone`），按 y。要用上面的完整名稱安裝；只打 `zhiyin` 不會問：還沒 tap 過 `mtmatt/tap` 時 Homebrew 找不到這個 cask，tap 過但還沒信任時會拒絕載入。信任之後只打 `zhiyin` 也可以，下面的更新與移除指令就是這樣用。沒有終端機可以回答時（例如在 CI 裡），可以先跑 `brew trust --cask mtmatt/tap/zhiyin`。
2. 安裝時會要求管理者密碼。
3. 裝好後大約十幾秒內，macOS 26 以上會打開「系統設定」請你確認加入「知音」（macOS 14、15 會直接加入）；「知音」已經在輸入方式裡的話就不會問。輸入方式裡沒有「知音」的話，到「系統設定 → 鍵盤 → 輸入方式 → 編輯… → ＋ → 繁體中文」選取「知音」並加入。

## 更新與移除

```sh
brew upgrade --cask zhiyin
brew uninstall --cask zhiyin
```

（若安裝的是輕量版，將 `zhiyin` 改為 `zhiyin-tone`；在兩版間切換時請先 `brew uninstall --cask` 原本版本再安裝另一版，個人詞庫與設定會保留。）

1. `brew upgrade`（和 `brew reinstall`）會先移除舊版再裝新版。在 macOS 27.2.1 上實測，中間大約 13 秒系統裡暫時沒有「知音」這個輸入方式，但 macOS 還記得它是開著的，新版裝好後就自己回來，不會再問。如果 macOS 在這段時間把「知音」從輸入方式拿掉，新版裝好後會自動加回，macOS 26 以上會打開「系統設定」請你確認。
2. `brew uninstall` 會留下學到的詞和設定（`~/Library/Application Support/Zhiyin`），之後重裝還在。加上 `--zap` 會把它們一起移到垃圾桶，並收回輔助使用（Accessibility）權限。
3. `brew uninstall` 不會把「知音」從輸入方式拿掉。在 macOS 27.2.1 上實測，移除後「系統設定」裡看不到它，但 macOS 還記得，重裝後直接回到輸入方式裡，不會再問。也想把「知音」從輸入方式拿掉的話，移除前先到「系統設定 → 鍵盤 → 輸入方式 → 編輯…」選取「知音」按 －。
