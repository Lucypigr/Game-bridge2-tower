# V1.21.0 實際驗證 — 2026-12-14（台灣）

- 基準 [V1.20.0 main](https://github.com/Lucypigr/Game-bridge2-tower/commit/230d9b63e96e7e3e8543c4ee2eb808c63c4acee6)；本次 [發布程式](https://github.com/Lucypigr/Game-bridge2-tower/commit/b3ee851738a4b0415a23659ca11ec2bf1b16ec21)。
- [Godot build + Pages deployment](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49333484431) 成功。正式 [version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 確認 1.21.0、b3ee851738a4b0415a23659ca11ec2bf1b16ec21。
- Godot 4.4.1：本地及 CI 匯入、14 組既有測試、410 項 V1.21 檢查，全部成功；未發現 GDScript 解析/執行錯誤。既有 headless 退出資源警告以及 CI ALSA 無音效裝置警告不影響測試成功（非實機聲音驗收）。
- 8 份既有玩法 JSON 逐檔與基準相同，20 張新完整立繪 SHA-256 各不相同，120 張縮圖與完整立繪路徑均存在。
- 本地 11 個畫面情境實際進入對應 UI 狀態；CI 64 個原有遊戲視角與 21 張本次 540×960 真實 Godot 截圖均成功。比較的左欄為 V1.20.0 實際畫面、右欄為 V1.21.0 實際畫面，非生成式界面 mockup。截圖採固定或受控遊戲情境（例如結算與 Boss），非宣稱玩家人工通關。
- Web export 成功，PCK 本機 50,507,008 → 55,029,504 bytes（約 +8.95%），正式 PCK HTTP 200、55,029,392 bytes；新高解析立繪/場景使用 Godot 有損匯入設定 0.85，原始 PNG 與未使用下載包不提交。
- 10 個正式對照 JPG 均從正式 Pages 下載並驗證 1080×960；十連及卡圖比較亦可下載。畫面檢視：主畫面隊長與入口、角色立繪/技能欄、場景、召喚網格可辨；普通與 Boss 戰維持相同盤面規則及主體構圖，調整卡框、符石、敵屬圖示與視覺層次。保留的舊素材在跨系列風格仍有差距，且沒有逐一驗收 120 張的每個全屏作品與所有姿勢。部分舊立繪有原本裁邊，主畫面未重繪其原畫。主要 UI 的驗收不等同商業品質主觀保證。

## 實際畫面（左舊右新）
- [主選單](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-home.jpg)
- [冒險章節](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-adventure.jpg)
- [圖鑑/背包](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-collection.jpg)
- [普通角色](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-ordinary.jpg)
- [高稀有度](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-rare.jpg)
- [黑金角色](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-blackgold.jpg)
- [戰鬥](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-battle.jpg)
- [Boss 戰](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-boss.jpg)
- [召喚結果](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-summon.jpg)
- [通關結算](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-compare-result.jpg)
- [十連抽結果](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-ten.jpg)
- [20 張卡面比較](https://lucypigr.github.io/Game-bridge2-tower/releases/b3ee851738a4/v121-card-art-comparison.jpg)
- [21 張 540×960 原始 PNG Actions artifact](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49333484431/artifacts/16781896133)

## 手機 Web
- [正式站手機瀏覽器驗證](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49333484240)：540×960 8 項既有實際觸控流程均 PASS；新增 390×844 測試未觸發召喚，存檔金幣與角色未改，原 run failure。測試座標按 540×960 畫布等比縮放及留黑居中修正，重測同一已發布 commit；[測試修正提交](https://github.com/Lucypigr/Game-bridge2-tower/commit/6e892e0246817eafd4926cc318166058055aa118) 與 [成功重測](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49336779027) 驗證同一正式 build。390×844 實際 canvas 390×844，等比觸控召喚座標 (239.78, 713.78)；360×780 實際 canvas 360×780，(221.33, 659.33)。兩個尺寸均完成 10 張新角色取得（6→16、2000→1100 金幣）、接續開詳情、全幅圖，實際畫面差值檢查與 reload 後存檔核對通過；[手機 PNG 證據附件](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49336779027/artifacts/16781087669)。該次新舊測試共 8+2 組通過。iPhone 真機及真機 FPS、所有 120 張完整立繪逐張顯示尚未實機確認。
