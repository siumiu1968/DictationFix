<div align="center">
  <img src="art/Icon.png" width="120" alt="DictationFix">
  <h1>聽寫急救 · DictationFix</h1>
  <p><strong>撳完聽寫鍵，咪高峰一閃就消失？</strong><br>
  重新啟動 Mac 的語音和音訊服務，保留手上的工作。</p>
  <p><a href="https://github.com/siumiu1968/DictationFix/releases/latest"><strong>下載 Mac 版</strong></a>　·　<a href="#english">English</a>　·　<a href="#build">從原始碼編譯</a></p>
</div>

## 甚麼情況適合用？

你在文字欄按下聽寫鍵，看到咪高峰圖示，還未講完第一個字，聽寫就自行停止。即使重新打開 App，換到另一個文字欄，仍然一樣。

這個工具針對其中一種成因。在實際遇到的個案中，macOS 成功啟動聽寫，但系統錄音服務隨即中斷，令本機語音辨識提早結束。重新啟動相關服務後，粵語聽寫恢復正常，毋須重新啟動 Mac。

| 你遇到的情況 | 建議做法 |
| --- | --- |
| 聽寫啟動後約一秒便消失，在多個 App 都一樣 | 試用「聽寫急救」 |
| 按鍵完全沒有反應 | 到「系統設定 → 鍵盤」檢查聽寫開關和快捷鍵 |
| 咪高峰一直開着，但聽錯語言或收不到聲 | 檢查聽寫語言、咪高峰來源和輸入音量，參閱 [Apple 支援](https://support.apple.com/zh-hk/guide/mac-help/mchlc480652b/mac) |

## 安裝與使用

**Apple 晶片 Mac · macOS 13 或以上 · 需要管理員授權**

> [!IMPORTANT]
> 重啟音訊服務會短暫中斷全機的聲音。請先結束通話和儲存錄音。

1. 從 [Releases](https://github.com/siumiu1968/DictationFix/releases/latest) 下載 ZIP，解壓後把 App 拖入「應用程式」。
2. 用 Spotlight 搜尋「聽寫急救」或 `DictationFix`，打開後在 macOS 授權視窗確認。
3. 看見「聽寫服務已重啟」後，回到文字欄按聽寫鍵，試講「今日天氣幾好」。

發行版使用本機簽署，未經 Apple 公證。macOS 可能阻止首次開啟。請先核對下載來源和 SHA-256，參閱 [Apple 的安全提示](https://support.apple.com/zh-hk/102445)，或自行編譯。

## 授權後會做甚麼？

工具只向下列三個指定帳戶的程序發出訊號，由 macOS 負責重新啟動。

| 系統程序 | 用途 | 訊號 |
| --- | --- | --- |
| `historicalaudiod` | 按需要提供錄音資料 | `KILL` |
| `coreaudiod` | 處理系統音訊輸入和輸出 | `TERM` |
| `corespeechd_system` | 處理系統語音擷取 | `TERM` |

工具比較執行前後的程序編號，確認舊程序已退出，並檢查後兩項服務已在運行。`historicalaudiod` 可以等到系統有需要時才再次啟動。最後仍要試講一句，才知道聽寫有沒有恢復。

授權由 macOS 處理。App 不接觸密碼、不錄音、不連網，關閉後沒有常駐程式。系統版本不同，服務名稱和行為也可能不同。你可以直接查看 [完整程式碼](Sources/main.swift)。

<a id="english"></a>
## English

**Does Mac Dictation disappear a second after you press the microphone key?** DictationFix restarts the macOS audio and speech services without rebooting your Mac.

It addresses one specific failure mode. In the original case, audio capture stopped unexpectedly just after Dictation started. Restarting the three services above restored Cantonese Dictation. If the key never responds, or Dictation stays open but gets the words wrong, check the [keyboard, language and microphone settings](https://support.apple.com/guide/mac-help/mchlc480652b/mac) first.

**Apple silicon · macOS 13 or later · Administrator access required**

1. Finish calls and save recordings. Restarting system audio briefly interrupts recording and playback across all apps.
2. Download the ZIP from [Releases](https://github.com/siumiu1968/DictationFix/releases/latest), unzip it and move the app to Applications.
3. Open DictationFix from Spotlight and approve the macOS prompt. Try dictating a sentence in a text field when it finishes.

The release is ad hoc signed and has not been notarized by Apple. macOS may block it. Verify the source and checksum, review [Apple’s safety guidance](https://support.apple.com/en-us/102445), or build locally.

The app checks that the old processes exited and the two persistent services are running. The on-demand audio process may start later. Only a dictation test can confirm that speech recognition works again. The app has no microphone capture, network requests, password storage or background agent.

<a id="build"></a>
## 從原始碼編譯 · Build from source

使用 Apple 晶片 Mac 和 Xcode Command Line Tools。以下指令只會編譯及檢查，不會重啟服務。

On an Apple silicon Mac with Xcode Command Line Tools, run these commands from the repository. They build and test the app without restarting audio.

```sh
./build.sh
swiftc -D TEST Sources/main.swift Tests/Checks.swift -o build/check
./build/check
```

輸出位置 · Output — `build/DictationFix.app`
