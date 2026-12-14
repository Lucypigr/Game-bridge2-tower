# Astral Relics development milestones

- [x] Free-drag orb matching and gravity
- [x] Elemental battle and HP
- [x] Basic combat presentation (temporary audio)
- [x] Starter active skills and cooldowns
- [x] Leader skills and team bonuses
- [x] Multi-wave stages and enemy skills
- [x] Card collection and team formation
- [x] Card levels, enhancement and evolution
- [x] Final polish and optimization: replace unsatisfactory character artwork, improve audio quality, combat and orb animation, mobile UX and performance, balance and regression testing.


Final pass replaces all 15 portraits and all three enemy sprites, adds licensed recorded audio and looping battle music, improves hit and gem landing VFX, limits idle redraw frequency and gently scales enemy stats with training. Save schema unchanged. Automated regression and visual capture are required for deployment; physical iPhone performance, audio preference and long-run balance remain subject to player testing.

V1.1: tower home with battle entry/resume, inventory and audio/asset controls; overhead enemy HP and attack/countdown; no leader skills in live game, legacy save metadata retained.

V1.8 advanced combat:
- [x] Independent multi-enemy HP, attacks, countdowns and direct touch targeting; surviving enemy auto-target on defeat.
- [x] Four orb marks travel with orbs, clear on match, and follow gravity. Enhanced +0.15 power per matched orb; locked prevents conversion; frozen prevents swapping for one turn; burning path costs 2.5% max HP per touched burning orb (up to 20% per turn).
- [x] Elemental trial first two floors feature two enemies; Hell bosses change form at half HP, gain attack and an elemental damage shield.
- [x] Skill training with 80 gold, effective cooldown reduction and persistent levels (up to 5, cooldown floor 1).
- [x] Original procedural black-gold cast effect, distinct from regular skills. Existing art and audio reused.

## V1.9.1 — 2026-12-13 (Taiwan): collection archive and licensed Star Guardian art
- [x] Replace AS01–AS05 card tiles and full portraits with five previously unused hand-illustrated JewelSaviorFREE archive sources; record exact filenames, adaptation and reporting obligation in ASSET_CREDITS.md.
- [x] All 60 cards available through the archive. Combine ownership, element, race, series and current rarity filters; clear filters, handle empty results, and open any card's complete portrait and skill details.
- [x] Dedicated Traveler and all mythology/faction pools; black-gold remains independent with Hell first-clear rewards, Star Guardians remain Star first-clear only. Card detail and collection preview show actual acquisition sources. Existing cards, stats, skill definitions and save schema unchanged.
- [x] Godot 4.4.1 local import; board, interaction and advanced regression suites exit 0, including all 60 card touch routes, all filter options, combined filters, all summon pools and old save/reward checks. Fixed only typed empty array return in skyfall_weights for Godot 4.4.1 (no change to weights or drop logic). Existing resource cleanup warnings remain.
- [x] GitHub Actions [49074282150](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49074282150): build/deploy succeeded, including Godot 4.4.1 import and tests, filter and Star detail 540×960 captures, Web export and Pages deployment. [Published build](https://github.com/Lucypigr/Game-bridge2-tower/commit/76361c9d89ce2d36fb43212ca89501343a902060); live version.json confirmed version 1.9.1 and this SHA. Physical iPhone interaction remains unverified.
- [ ] JewelSaviorFREE public-use report: official form returned 404; alternate contact not verified, report remains outstanding.

## 2026-12-13 — V1.10.0 大型卡池擴充
- 以 V1.9.1 main 為基礎；保留原 60 張卡資料、ID、戰鬥盤面和既有存檔格式。新增 CE01–05、ME01–05、MC01–05、WB01–05，初始六星、99 級上限；合計 80 張、四個五屬性系列。
- 凱爾特：潮汐控珠／延時、連火三回合爆發、溢補與淨化、多屬性充能、冥鴉延遲追擊。美索不達米亞：轉換強化、直傷爆發、心珠護盾、實際 Combo 增益、低血量爆發。機械：消除自身屬性每回合蓄 1、成功施放蓄 1，三能量上限；滿能普攻追擊後歸零，新戰鬥重置，樓層延續；純六人機械編隊加成。獸靈：兩組同屬追擊、高 Combo、低血量護盾，純六人獸族加成。
- 四個普通召喚系列、圖鑑六頁和系列過濾、詳情、編隊、強化進化、存檔；黑金及星界首通保留原設定。
- 20 張各異的真人歷史繪畫／早期開放授權奇幻插畫，20 張縮圖及完整來源構圖。素材逐一列於 ASSET_CREDITS.md；新版未擴用 JewelSaviorFREE，舊通報失效尚待處理。來源與既有日系美術存在風格差異。
- 回歸測試與新技能測試：Godot 4.4.1 本地驗證；CI/Pages 結果待遠端執行。
- 遠端驗證補記：GitHub main 程式提交 f22a5fd0dc4fd824e729b9ea611c46f9ac7455cd；[Actions 49076832786](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49076832786) build / deploy 均 success。本機及雲端 Godot 4.4.1 匯入、board_test、interaction_test、advanced_test 全過；16 張 540×960 畫面、Web 匯出均成功。正式 [version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 已核對 1.10.0 與 f22a5fd0dc4f；檢視 [圖鑑](https://lucypigr.github.io/Game-bridge2-tower/releases/f22a5fd0dc4f/expansion_inventory-preview.png)、[機械卡詳情](https://lucypigr.github.io/Game-bridge2-tower/releases/f22a5fd0dc4f/expansion_detail-preview.png)、[召喚](https://lucypigr.github.io/Game-bridge2-tower/releases/f22a5fd0dc4f/expansion_summon-preview.png)、[能量](https://lucypigr.github.io/Game-bridge2-tower/releases/f22a5fd0dc4f/expansion_energy-preview.png)及篩選畫面，未見明顯溢出。iPhone 真機尚未操作；既有資源釋放警告不影響退出碼，實戰長期平衡待觀察；舊 JewelSaviorFREE 通報仍未履行。永久入口 https://lucypigr.github.io/Game-bridge2-tower/ 。

## 2026-12-13 — V1.11.0 隊伍技能與流派深化
- 80 張卡及原卡面、ID、技能、數值保持不變。新增規則表 7 種隊伍共鳴、4 種角色 ID 組合；每隊選擇至多一項、資格重驗與安全停用。神聖契約進關及新樓層減 CD（初始 CD 本來為 0）。
- 通用兼具讀取原始符石力量、來源目標重疊取最高，支援心珠攻擊及屬性回復，不增加自然消除、蓄能、Combo 或解盾。共鳴追擊取單次原始普攻，不遞迴；護盾只在同回合敵方反擊生效。
- 背包新增隊伍編成入口：五組命名預設、隊長、隊員、屬性種族、隊伍數值、共鳴資格／詳細條件；觸發資訊沿用戰鬥狀態列。實際開始結算或成功施技後鎖定配置直到戰鬥結束。
- 存檔升級 v3，舊 v1/v2 隊伍遷移第一組，收藏、養成、金幣、試煉保留。新字型補字使用 Noto Sans CJK TC（OFL），沒有新立繪。
- Godot 4.4.1 本地匯入、既有三套回歸、共鳴測試 68 項斷言通過；CI 將再跑全套及 18 張 540×960 預覽、Web 匯出／Pages 部署。遠端驗證待補記，iPhone 真機未驗。

- 遠端驗證補記：main 程式提交 3aacb4454a2d497a57a522533d776e7e9f3ded25；[Actions 49084121657](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49084121657) build / deploy 均 completed / success，Godot 4.4.1 匯入與四套測試（新增 68 項斷言）、18 張 540×960 擷取、Web 匯出及 Pages 成功。正式 [version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 已核對 V1.11.0 與此 SHA，入口與 release HTML 可載入；目視檢查 [編隊共鳴](https://lucypigr.github.io/Game-bridge2-tower/releases/3aacb4454a2d/team_resonance-preview.png) 及 [共鳴詳情](https://lucypigr.github.io/Game-bridge2-tower/releases/3aacb4454a2d/team_resonance_detail-preview.png)，未見明顯溢出。iPhone 真機操作與長期平衡仍待確認；舊資源清理警告不影響退出碼。

## 2026-12-13 — V1.12.0 主線冒險與高難度關卡
- 新冒險入口提供主線、元素試煉、資源副本、極限挑戰。新增 20 關（主線三章 12 關 50 層、三資源副本 9 層、五極限挑戰 37 層），依逐關規格合計 **96 層**（委託總數寫 95，但逐關數量加總 96，保留全部）。原灰岩之境與五屬性四難度保留。
- `data/adventure.json` 明確配置每層敵人 ID、屬性、HP/ATK/防禦/回合、敵技、素材、階段、掉落及三成就；主線依序解鎖，資源與高難永久可重複。新關使用固定數值不隨玩家升級膨脹。
- `battle.gd` 新增回合資料（首批／天降、自然／額外 Combo、色數、實消數、強化珠、成功施技數）；自然、首批、指定屬性、首批指定屬性、多色、強化、首批禁消盾皆資料驅動，失敗 20% 傷害、不借用上一回合或兼具／虛擬 Combo。主動直傷及普攻／追打各自判定，防禦獨立結算、有正傷害的最低值 1。入場 CD 干擾及每回合成功施技上限，複合盾需同時滿足；多階段獨立生命條，超額及同回合後續傷害不可跳過階段。
- `main.gd` 主塔冒險入口、章節、關卡列表、逐樓層預覽、獎勵、隊伍預設切換、敵技小提示／詳情、Boss 階段提示、勝敗收益與返回／再挑戰；沿用 540×960 戰鬥盤與原美術。既有 80 張卡／11 共鳴／5 預設不改。新字型補字 Noto TC OFL，無新增角色插畫；JewelSaviorFREE 舊通報仍未完成。
- `profile.gd` 在 v3 加入獨立冒險通關／成就欄位，v1/v2/v3 舊存檔預設空白，原收藏與試煉首通不覆蓋；全關成功一次結算敵人掉落（既有金幣及上陣 XP），首通及各三成就僅一次，普通重複獎勵不限次數。
- 官方 Godot 4.4.1 本機匯入、四套既有回歸與新 adventure_test 240 斷言；全部 20 關／96 層及資料欄位、新敵技、首批／天降、主動直傷、階段鎖、多敵、獎勵遷移、實際選單觸控，30 隨機盤凍珠解除。受控合法盤面進行各關 Battle 模型驗證：初始 Lv1 M01/M02、Lv3 M03/M04 和資源副本，純水、五色、神族、黑金與機械／獸族策略；五高難各兩路線（不需黑金）全過，X05 機械 20 回合、獸族 17 回合（Lv90）。此為受控自動化盤面，不代表真人解盤效率或全隨機實機平衡；2–5 分鐘副本時長與 iPhone 真機待實測。
- 遠端驗證補記：main 程式提交 e03fbdf490ec6521918ffc35df1828f6837da0cd；[Actions 49088155314](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49088155314) build / deploy 均 completed / success。Godot 4.4.1 匯入、五套測試、22 張 540×960 擷取、Web 匯出及 Pages 完成。正式 [version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 核對 1.12.0 與程式 SHA；永久入口及 release HTML HTTP 200。目視檢查 [冒險列表](https://lucypigr.github.io/Game-bridge2-tower/releases/e03fbdf490ec/adventure_list-preview.png)、[關卡詳情](https://lucypigr.github.io/Game-bridge2-tower/releases/e03fbdf490ec/adventure_detail-preview.png)、[戰鬥](https://lucypigr.github.io/Game-bridge2-tower/releases/e03fbdf490ec/adventure_battle-preview.png)、[敵技說明](https://lucypigr.github.io/Game-bridge2-tower/releases/e03fbdf490ec/adventure_enemy-preview.png)，無明顯溢出。額外本機合法拖珠搜尋，初始 Lv1 M01 在三組隨機種子 7/42/117 分別 3/5/5 回合通關。雲端 Chrome 正常重導新版本但缺 WebGL2、未能實際操作 Web 遊戲；iPhone 真機、資源副本真人時長及長期平衡尚待確認。既有資源清理警告不影響退出碼。

## 2026-12-13 — V1.13.0 限定角色副本與 Boss 掉卡
- 新增傳承秘境兩類共 10 關 50 層，總計 30 個冒險關卡／146 層。SP01–05 初始 5★ 可依既有機制進化 6★；OL01–05 初始 6★，三圍均不全面優於對應黑金。原 80 卡及 20 關資料逐物件比較相同。原 11 共鳴、5 預設、試煉、既有養成及操作保留。
- SP：冰凍／燃燒定向淨化、局部轉珠及強化、持續回復、延時、延遲及護甲削弱。OL：追擊、血契爆發、回復及持續增益、強化與護盾、延遲削弱暗屬爆發。沿用原有效果，通用擴充定向淨化、定時回復及實際防禦削弱（同類取最高、樓層解除護甲削弱）。
- L01–05 完成 M04 解鎖；L06–10 需 M12 及對應精靈關通關。每次成功 35%／第三次必得精靈；霸主首通必得。已擁有不再掉落；無關召喚／灰岩送卡排除。v3 相容新增保底、冒險嘗試序號與已結算序號，勝利事件只結算一次；重載不接受舊事件。
- UI：傳承秘境分類、精靈和霸主分頁，Boss 立繪／卡面、掉落機率與保底、未解鎖條件、掉卡演出與查看技能入口、圖鑑系列篩選及專屬取得方式。掉落後立即入收藏。
- 十張真人手繪來源：Era of Magic 6 張（2021，CC BY-SA 4.0）、Wesnoth 4 張（Kitty 兩張、LordBob 藍色改作龍、doofus-01 棕熊，GPL 或 CC BY-SA 4.0），逐一詳見 ASSET_CREDITS.md；原 GPL 來源與授權附於 assets/licenses，未新增 AI 或 JewelSaviorFREE 新素材，既有通報 404 仍未解決。補字 Noto TC SIL OFL 1.1。
- 本機 Godot 4.4.1 匯入與六套自動化測試，新增 legacy 451 項斷言（50 層、保底、無關來源排除、重複勝利、存檔、全部新卡實際主動／隊長／被動、養成進化、觸控與掉落詳情）。受控合法盤面：初始 Lv16 五精靈全通，Lv65 機械及獸族各通五霸主（7–12 回合）；非真人隨機盤平衡。CI 27 張實際擷取與 Web 匯出、Pages 待遠端驗證；iPhone 真機未測。

- 遠端驗證補記：main 程式提交 bde4f2b68289a6874e0a5a1066630f3b199a3034；[Actions 49098223498](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49098223498) build / deploy 均 completed / success。Godot 4.4.1 匯入、六套測試（新增 451 項）、27 張 540×960 擷取、Web 匯出及 Pages 全部成功。正式 [version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 核對 V1.13.0 與 SHA，入口重導及 release HTML HTTP 200。下載並目視檢查 [傳承秘境](https://lucypigr.github.io/Game-bridge2-tower/releases/bde4f2b68289/legacy_list-preview.png)、[副本詳情](https://lucypigr.github.io/Game-bridge2-tower/releases/bde4f2b68289/legacy_detail-preview.png)、[Boss](https://lucypigr.github.io/Game-bridge2-tower/releases/bde4f2b68289/legacy_boss-preview.png)、[掉卡](https://lucypigr.github.io/Game-bridge2-tower/releases/bde4f2b68289/legacy_drop-preview.png)、[圖鑑](https://lucypigr.github.io/Game-bridge2-tower/releases/bde4f2b68289/legacy_codex-preview.png) 均正常，畫面為 Godot 測試情境擷取。iPhone 真機、真人 Web 遊玩及長期隨機盤平衡未測，未宣稱通過；遊戲內舊 JewelSaviorFREE 通報 404 仍待處理。

## 2026-12-13 — V1.14.0 無限迴廊與星辰試煉塔
- 主線第二章 M08 通關解鎖星辰試煉塔，固定十區 50 層，每五層守關、每十層區域首領，第50層星辰終焉者三階段；每區留續航樓層。試煉塔30層通過解鎖無限迴廊；按種子及樓層生成，當前樓層單獨存放，50層後混合高區配置，以對數成長和 HP 2,000,000／攻 18,000／防 5,000 上限防溢位。
- 延續既有 Battle / Board：單層切換保留生命、技能 CD、蓄能、護盾、增益、隊伍共鳴、盤面、回合及最高自然 Combo。每十層休整三選一（最後一層直接完成），回復60%、CD -3 或去除不利標記；神聖契約正常在新層觸發。
- v3 存檔增加長期挑戰及兩模式紀錄，無清除舊檔。同一時間一場，鎖定隊伍及養成；開始樓層、完成樓層、休整後原子保存；中途重新載入回到該層開始，保留生成配置和 RNG，里程碑結算／休整不可重領。重複收益以實際通過整個五層／十層區塊發放累計掉落，首通另給金幣、XP；既有金幣用於技能養成。五稱號僅收藏，不增加倍率。
- 入口、區域、隊伍、最高紀錄、目前層數、休整及成果畫面沿用直式 UI；主畫面支援繼續及二次確認放棄。90 卡、11 共鳴、5 預設、30 冒險關／146 層及掉卡、保底、原試煉不改。
- 無新增角色插畫，重用既有素材；新增 Noto TC OFL 補字，ASSET_CREDITS.md 記錄。原 JewelSaviorFREE 通報 404 未完成。
- Godot 4.4.1 本地匯入、六套既有回歸、834 項新挑戰檢查通過；七種 Lv90 受控盤面隊伍通過50層（純色79、五色73、神79、魔75、機械71、獸67、傳承127回合），Lv20 初始隊通過前10層。150層生成／100,000,000層數值邊界，兩模式完整結算（交易測試用受控勝利事件）、原生存檔與恢復及重複獎勵防護通過。不是人類轉珠實戰，iPhone 真機待測。Web 匯出及 Actions／Pages 遠端驗證待補。

- 最終遠端驗證：主程式提交 [51900621e3ac](https://github.com/Lucypigr/Game-bridge2-tower/commit/51900621e3ace25382fefe7656fc032b15a1ab99)，初版 Pages 49103098594 與 Web 49103290526 成功；目視擷取修正主畫面放棄按鈕下的舊隊伍列邊框及分類文字。正式發布提交 [a0ebfb746328](https://github.com/Lucypigr/Game-bridge2-tower/commit/a0ebfb746328972bc757f73dbe605a43e2fc8724)，[Actions 49103610237](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49103610237) build 與 deploy 均 completed / success，Godot 4.4.1 匯入、七套測試（834 新檢查）、33 張 540×960 截圖、Web 匯出均成功。正式 [version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 已核對版本及 SHA，release HTML HTTP 200。
- 獨立 [手機尺寸 Chrome Web 回歸 49103610219](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49103610219) completed / success，隔離舊 v1 測試存檔從正式網站進塔、實際觸控移珠、重新整理、繼續挑戰，localStorage 快照完全相同；盤面影像差值移珠後 3.173、恢復後 0.0，驗證確實是相同盤面，而非僅保存層數。測試畫面 artifact: [challenge-mobile-web](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49103610219/artifacts/16671678057)。
- 正式畫面已下載目視： [星辰試煉塔](https://lucypigr.github.io/Game-bridge2-tower/releases/a0ebfb746328/long_tower-preview.png)、[無限迴廊](https://lucypigr.github.io/Game-bridge2-tower/releases/a0ebfb746328/long_infinite-preview.png)、[守關 Boss](https://lucypigr.github.io/Game-bridge2-tower/releases/a0ebfb746328/long_boss-preview.png)、[休整](https://lucypigr.github.io/Game-bridge2-tower/releases/a0ebfb746328/long_rest-preview.png)、[繼續挑戰](https://lucypigr.github.io/Game-bridge2-tower/releases/a0ebfb746328/long_resume-preview.png)、[結算](https://lucypigr.github.io/Game-bridge2-tower/releases/a0ebfb746328/long_result-preview.png)。未見明顯文字或控制重疊。永久入口 https://lucypigr.github.io/Game-bridge2-tower/ 。iPhone Safari 真機及真人隨機盤面長期難度尚未確認，受控盤面通過不等於真人通過。

## V1.15.0｜角色昇華、潛能解放與進化分支（2026-12-13）
- 實作90張角色的昇華 I–IV（各角色等級上限25/50/75/100%、有效通關3/6/10/15、費用100/200/400/600），前三階分別生命/攻擊/回復+5%，IV依角色定位配置個人攻擊、回復、控珠、首次團隊減傷、或冷卻能力。
- 16張角色共32種分支，W001/F001/G001/L001/D001/W002、SP01–SP05、OL01–OL05。沿用既有進化20%三圍與原技能資料，戰鬥建立副本才套用分支；首次追打有限、OL01護盾以最大生命10%為上限且回合結束失效，OL02低血有效攻擊回復2%。既有開場通常 CD 0，技能型昇華在有進場干擾時減1，否則首次施技減1（最低1）。
- 覺醒聖域 AW01–AW05 各5層，主線 M08 後解鎖。有效通關僅記錄實際上陣，已滿級、進化、昇華IV且屬性相符者才可完成試煉。一般解放600金幣、霸主1000金幣，免費切換分支。長期挑戰每完成獎勵區段記1次有效通關（未完成區段退出不計），快照鎖定養成。
- 養成畫面：一/十/至滿級次數精算、三圍預覽、技能冷卻和進化費用、昇華節點、解放條件及分支比較，保留90張立繪。
- 驗證：Godot 4.4.1 既有七套測試通過（包括834項挑戰檢查），新增954項昇華測試全部通過，五試煉各由兩種受控盤面隊伍通過。受控盤面不等同真人試玩。GitHub Actions 匯入、測試、畫面擷取、Web匯出及Pages部署全部成功。正式版540×960觸控Chrome回歸通過：移珠、樓層快照恢復、批次強化、昇華、潛能解放、分支切換與重新載入。首輪合成測試存檔缺五組預設而被正確拒絕，修正後第二輪成功，未改動正式遊戲。iPhone真機未測試。
- 資料：data/growth.json、data/awakening.json；實作：scripts/growth.gd、profile.gd、battle.gd、challenge.gd、main.gd、adventure.gd；測試：tests/growth_test.gd。

- 發布：4090f52171a0840c42dc001f99452f3fd4ac1bdd，https://lucypigr.github.io/Game-bridge2-tower/ （version.json 實測 1.15.0）。Actions：https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49106306761 ；手機尺寸驗證：https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49106813365 。

## V1.16.0｜星痕神器與戰鬥蓄能系統（2026-12-13）
- 新增15件資料驅動神器（AR01–15），初階6能／高階8能／傳說10能，各隊伍預設獨立裝備且可共用；主線M04、五屬地獄級與X01–05首通解鎖。舊存檔依既有首通紀錄補發所有權，不重發角色、經驗或金幣。
- 戰鬥能量上限10，實際消珠回合+1、5自然Combo以上+2；每回合一次，納入敵方技能次數限制。無合法目標不消耗。沿用既有效果執行器，不觸發角色施技共鳴及機械蓄能。攻擊倍率沿用原有結算，世界樹回血與原再生取最高值，天穹神盾不與既有減傷重疊；鎖凍珠不可被重整，燃燒標記保留。數值維持需求初始值。
- 長期挑戰鎖定神器資料、能量、使用狀態及增益，使用原樓層檢查點，舊快照無神器可恢復。角色90張、11共鳴、5預設、昇華及原關卡資料不變。
- 新增隊伍神器欄、15件圖鑑、戰鬥小型蓄能按鈕、確認取消與成功音效。15件獨立 Lorc CC BY 3.0 奇幻向量圖示（非AI；非手繪立繪），逐項來源見 ASSET_CREDITS.md；保留原素材授權未解決紀錄。
- 本地 Godot 4.4.1 匯入、8套原回歸測試通過（包括挑戰834、昇華954）；新增175項神器檢查全過；受控盤面三種神器隊伍完成50層試煉塔，機械隊20層無限迴廊。Web 匯出成功；本機系統 Chromium 缺執行檔，另找到可用 Chromium，以540×960觸控完成舊養成、移珠、神器裝備、5→6蓄能、取消、施放扣6能與快照恢復；取消前後盤面差值0、施放後8.957、恢復後0。iPhone真機及真人平衡試玩尚未驗證。
- 位置：data/artifacts.json、scripts/artifact.gd、profile.gd、battle.gd、challenge.gd、main.gd、tests/artifact_test.gd；發布狀態：初版 e0ac98c51978b7b81bccc280e18cb41aef312319 [Pages 49125147346](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49125147346) 及 [正式Chrome 49125147380](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49125147380) 全成功，實際觸控移珠、舊養成、神器選擇、蓄能、取消、施放及重新整理通過，[18張瀏覽器畫面](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49125147380/artifacts/16680658826)。目視後修正神器確認畫面層級及圖鑑整數能量標示，最終提交 [2c77312addbb](https://github.com/Lucypigr/Game-bridge2-tower/commit/2c77312addbb723da83df43ee658e6f30e8f4a83)，[Pages 49125642752](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49125642752) 匯入、全部回歸、175項新增檢查、畫面擷取、Web匯出及部署均成功。正式 [version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 確認1.16.0及最終SHA，release HTML HTTP 200。最終 [Chrome 49125642761](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49125642761) completed/success，從正式 2c77312addbb 實際觸控、恢復、養成、神器裝備、自然消珠蓄能、取消不改盤、施放及刷新均通過；移珠後影像差值4.4698，恢復0.0。[18張實測畫面](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49125642761/artifacts/16681312590)。
- 正式畫面：[神器圖鑑](https://lucypigr.github.io/Game-bridge2-tower/releases/2c77312addbb/artifact_catalog-preview.png)、[隊伍](https://lucypigr.github.io/Game-bridge2-tower/releases/2c77312addbb/artifact_team-preview.png)、[戰鬥](https://lucypigr.github.io/Game-bridge2-tower/releases/2c77312addbb/artifact_battle-preview.png)、[神器確認](https://lucypigr.github.io/Game-bridge2-tower/releases/2c77312addbb/artifact_cast-preview.png)。正式遊玩 https://lucypigr.github.io/Game-bridge2-tower/ 。

## V1.16.1｜戰鬥流暢度、敵人血條與通關結算優化（2026-12-13）
- 戰鬥動畫維持實際傷害與消珠順序，六角色快速連續攻擊、加速消珠／下落／天降、敵攻與普通換層；Boss 進場保留稍長提示。非同步結算加入戰鬥世代檢查，防止舊動畫操作新戰鬥。4.4.1 同場景實測舊→新：六攻 2173→1172ms（46.1%），普通換層 1345→456ms（66.1%），兩組消珠結算 1636→911ms，含一次天降的相同種子完整回合 2077→1089ms（47.6%）。
- 敵人上方保留獨立資訊列（血條、攻擊、CD、敵技與階段），點擊顯示名稱、精確生命值及敵技；立繪不與資訊列、神器或長期挑戰進度重疊。90張卡與全部素材沿用，無新增插畫。
- 新戰鬥依有效技能 CD 初始化，先進場干擾、再昇華與神聖契約減 CD；首施技不再額外折扣，後續樓層與 Boss 不重置，舊挑戰快照實際 CD 保留。
- 九種模式統一全畫面勝敗結果；依真實領獎資料、有效經驗與升級、新角色、神器、成就及里程碑呈現；確認返回主塔並清除舊動畫狀態，短暫防重複點擊。長期挑戰保留里程碑、休整與快照，只有整場結束才顯示結果。舊存檔若無有效經驗明細則顯示原紀錄的每人發放量，不捏造細節。Web 存檔明確回傳寫入結果。
- Godot 4.4.1 本地匯入、9套既有回歸、419項新版檢查全過（新戰鬥CD、敵人圖形範圍、動畫耗時、防過期動畫、各模式結算、重複領獎保護、長挑戰恢復與神器獎勵）。受控盤面不等同真人試玩；iPhone真機未測試。Web與正式Pages遠端結果待部署後核對。
- 手機實際畫面核對：存檔已寫入卻誤顯失敗，改以 localStorage 讀回比對及字串狀態；補正兩個缺字文字與長期挑戰樓層標籤壓住敵技詳情的繪製順序。手機端受控末層實際移珠勝利、結算、快速重複確認、返回主塔與重載金幣不變均通過。
- 正式發布完成：最終 [bb2c266e2f08](https://github.com/Lucypigr/Game-bridge2-tower/commit/bb2c266e2f08cf627adfc6fb6df3ba5ce14ed036)，[Pages 49131294236](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49131294236) build/deploy success，遠端 419 項新檢查全過（六攻實測1183ms、普通樓層449ms），9套既有回歸、全部畫面擷取及Web匯出成功。正式 [version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 確認1.16.1及最終SHA，release HTML HTTP 200。
- 正式 [Chrome 49131294197](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49131294197) completed/success，從正式版 bb2c266e2f08 觸控移珠及快照恢復（盤面影像差值2.1831、恢復0.0），養成、神器、受控末層實際移珠勝利、全螢幕結算、快速連點確認、返回主塔、重載金幣不變、敵技視窗層級及多敵人畫面通過。[瀏覽器截圖](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49131294197/artifacts/16683582103)。正式擷取：[單敵](https://lucypigr.github.io/Game-bridge2-tower/releases/bb2c266e2f08/polish_single-preview.png)、[雙敵](https://lucypigr.github.io/Game-bridge2-tower/releases/bb2c266e2f08/polish_multi-preview.png)、[CD](https://lucypigr.github.io/Game-bridge2-tower/releases/bb2c266e2f08/polish_cooldown-preview.png)、[結算](https://lucypigr.github.io/Game-bridge2-tower/releases/bb2c266e2f08/polish_result-preview.png)、[主塔](https://lucypigr.github.io/Game-bridge2-tower/releases/bb2c266e2f08/polish_home-preview.png)；實際下載並目視核對。iPhone真機與真人全關卡平衡尚未驗證；受控盤面與觸控瀏覽器回歸不等同真人全程試玩。

## V1.17.0｜主線第四章：星海深處（2026-12-14，台灣）
- 延續 V1.16.1；主塔→星痕冒險→第四章。M12 通關後依序開放 M13 星海之門（5層／Lv43）、M14 裂星之境（5層／Lv47）、M15 光暗交界（6層／Lv52）、M16 星海王座（6層／Lv57）；總主線16關72層、冒險（不含覺醒）34關168層。
- 既有實消／首批／強化／複合盾、進場冷卻、雙敵、異常珠、每回合限技及多階段首領聯合運用。M16 三階段各自生命30,000／35,000／40,000；四關獨立首通、三成就及可重複金幣／EXP。沿用原 v3 存檔、90卡、11共鳴、5預設、15神器及全部既有關卡；原30關資料逐物件相同，未新增美術，原授權通報待辦不變。
- Godot 4.4.1 本地匯入、10套回歸全部退出0（adventure 297項，零失敗）；五色及機械隊（推薦等級+5）各通過四關受控盤面，分別6/7/8/10及5/6/8/10回合，不等於真人難度。Web匯出成功。本機540×960 Chromium 實際點擊第四章、關卡、樓層預覽及進戰；發布後仍待遠端CI及正式入口核對，iPhone真機未測。
- 正式發布完成：[7eb7929b2974](https://github.com/Lucypigr/Game-bridge2-tower/commit/7eb7929b29740e0c6e50fa1fd67e80a3703e4c3c)，[Pages 49133026534](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49133026534) build/deploy 均 success，Godot 4.4.1 全套測試、含第四章列表／詳情／首領的擷取與Web匯出成功。正式 version.json 已核對 1.17.0 及此 SHA，release HTML HTTP 200。正式 [第四章列表](https://lucypigr.github.io/Game-bridge2-tower/releases/7eb7929b2974/chapter4_list-preview.png)、[關卡詳情](https://lucypigr.github.io/Game-bridge2-tower/releases/7eb7929b2974/chapter4_detail-preview.png)、首領畫面已下載目視（首領為受控擷取，樓層標籤沿用進場提示，不代表真人已打至末層）。獨立 [Chrome 49133026401](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49133026401) completed/success，正式站舊挑戰、養成、神器、勝敗結算及第四章觸控／預覽／進戰／重載通過。iPhone 真機與真人全關平衡仍待驗證。

## V1.18.0｜大型卡池擴充・諸神紀元（2026-12-14，台灣）
- 使用最新 V1.17.0 主線第四章為基準（避免覆蓋已發布第四章）。新增30張普通角色、六系列：印度 IN01–05、希臘第二篇 GH01–05、人族遠征軍 HM01–05、原初龍裔 PD01–05、深淵契約 DC01–05、幻境妖靈 FS01–05。總計120卡、90項新增主動／隊長／被動配置；新卡全數昇華I–IV，五星人族／精靈可進化六星，六星神／龍／魔族以定位平衡既有角色。原90卡資料逐物件完全相同；原有11共鳴、15神器、5預設、16潛能分支和第四章均保留。
- 星空召喚新增5池並分頁；希臘第二篇歸希臘普通池；圖鑑系列獨立、8頁，每次顯示4個完整尺寸頁籤，五種條件交叉篩選。取得、編隊、角色詳情、養成均接入。30張獨立歷史手繪素材（Era of Magic CC BY-SA 4.0、Wesnoth GPL-2.0-or-later，原圖與署名見 ASSET_CREDITS.md）；原初龍裔為有翼龍人，部分神話／妖靈以原創奇幻形象詮釋，非專為本作繪製。原 JewelSaviorFREE 通報404未解。縮圖320px，完整立繪按需載入最多4張快取，授權原始檔僅於原始碼與公開授權下載區提供。
- 新效果：血焰魔將消耗25%當前HP但至少留1，HP=1拒絕施技；本批新卡每人每回合一次，三張新延遲技能全隊共用3回合限制並尊重敵方免疫，既有技能規則不動。其餘重用實消、自然Combo、強化、連消、追擊、回血、減傷及兼具。
- 本機Godot 4.4.1匯入、10套原有回歸退出0（圖鑑120卡逐一實際觸控、每個篩選選項、新池及限定卡排除；戰鬥六攻1191ms、換層456ms）。新增 gods_test.gd 637項零失敗：逐卡施技／隊長和被動獨立對照、開場CD、扣血與防循環、普通卡抽取、六系列受控 M05 勝利（皆4回合）、長期挑戰快照恢復。原始90物件及成長／潛能逐物件比對相同。Web匯出完成；正式Pages及Chrome手機尺寸回歸待遠端結果。iPhone真機、真人試玩與全高難度平衡仍待確認。
- 正式發布：[e947b15de7d6](https://github.com/Lucypigr/Game-bridge2-tower/commit/e947b15de7d61669721be0184dd9192fa7d46eae)，[Pages 49137133589](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49137133589) build/deploy completed/success，遠端10套原回歸、新增637項零失敗、58張實際畫面擷取及Web匯出成功（六攻1189ms、普通換層456ms，60個新藝術資源已驗證）。[version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 核對1.18.0與該SHA、release HTML HTTP 200。額外本地84項相容性測試零失敗（11共鳴、15神器與魔族獻祭搭配）。正式 [圖鑑7](https://lucypigr.github.io/Game-bridge2-tower/releases/e947b15de7d6/gods_album1-preview.png)、[圖鑑8](https://lucypigr.github.io/Game-bridge2-tower/releases/e947b15de7d6/gods_album2-preview.png)、[召喚](https://lucypigr.github.io/Game-bridge2-tower/releases/e947b15de7d6/gods_summon-preview.png)及六隊畫面（gods_team_in/gh/hm/pd/dc/fs-preview.png）均下載目視。
- [正式 Chrome 49137133686](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49137133686) completed/success，540×960 實際觸控：舊挑戰拖珠與重載（盤面差值3.1733、恢復0.0）、養成／潛能、神器、受控末層實際勝利與結算、第四章，以及新召喚池抽HM01、詳情、編隊、開場CD、受控已就緒快照觸控施技造成實際盤面變化、存檔重載；[瀏覽器截圖](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49137133686/artifacts/16685719793)。瀏覽器日誌有單次未定位非阻斷資源404，所有斷言通過；iPhone真機、真人試玩及全高難度平衡仍待確認。

## V1.19.0｜種族符石、盤面地形與進階敵技（2026-12-14，台灣）
- 以 V1.18.0 main 為基準；新增法則試煉 LAW01–05（種族初醒4層／幾何迷宮5層／星痕裂境5層／法印守門者6層／萬象法則之主7層），共27戰鬥樓層；第二章通關開前兩關、雙試煉及第四章逐步解鎖。全冒險39關（不含覺醒），原34關逐物件相同，120卡、11共鳴、15神器、5編隊、原養成、塔與迴廊資料未修改。
- 獨立符石種族層及固定地形層；七族三印記真實消除效果每回合至多一種；友方進場3、實消後最多補2、上限6，敵方指定印記另由法則提供。種族與屬性、強化／鎖定／凍結／燃燒互不覆蓋；裂痕5%上限10%、星光3%上限9%，每地格每回合一次。結算一般攻擊、常規及種族回復、星光、裂痕、燃燒、敵反擊；龍族與共鳴單回合盾取較大值。
- 首批恰好Combo、指定粒數、橫直連線、種族印記、星光及交替法印沿用 guards，未解20%，直傷不借用上一回合。萬象首領三階段分別數量、印記與星光、交替與多色。實際合法拖曳範例用於可解性檢查，必要時明示法則整盤（保留異常及印記，凍結可解），不改玩家實消結果；可拍敵人資訊查看路線圖。種族徽記、地形邊框原創程式繪製，新字形為現有 OFL 字型子集，ASSET_CREDITS 已更新。
- 本機 Godot 4.4.1 匯入、Web匯出、11套既有回歸退出0；新增 law_test.gd 3,093項零失敗（864組初始種子盤面、實際拖曳、六屬性七族、異常、敵技、存檔、解鎖、地形上限、三隊五關共15次受控勝利）。三隊（初始六人、印度神族、龍族混搭）各在Lv85上限內，通關回合依序5/7/12/11/19、4/5/5/6/14、4/6/6/7/14。受控拖曳不等同真人試玩與推薦等級平衡；iPhone真機未測。540×960本機Chrome初版受控引導真實觸控通關種族初醒4/4（8回合，+680金幣），存檔重載成功；目視後改善下回合路線至少2種攻擊色及敵技提示位置，最終正式Pages與Chrome回歸待核對。
- V1.18.0舊Web本地重新載入時所有可見資源HTTP 200，未重現當時單次404；正式舊版逐一核對7個必要Web資源HTTP 200，舊release/favicon.ico HTTP 404；新版補上PNG、ICO與顯式圖示連結及HTTP錯誤URL追蹤。原CI未記錄請求URL，不能斷言該次404必是favicon。
- 最終本機驗證：law_test.gd 最終一次3,096項零失敗（實戰回合數不同導致動態檢查次數變化）；額外91項相容性檢查零失敗（11共鳴、15神器、神／魔真實傷害、無消珠不補印記、印記上限與保留）。推薦等級+5（三隊各關Lv40/50/60/70/80）另15次受控攻略全部勝利：初始六人5/8/11/10/21回合、印度神族5/7/7/6/13、龍族混搭6/8/8/9/16。最終Web版540×960 Chrome真實觸控種族初醒4/4（4回合、+780金幣、三目標達成、結算返回主塔與重載存檔通過）；另以受控前置解鎖進入星痕裂境，實際拖曳驗證神族15%增益與裂痕損傷。
- 正式發布：[8f4bf7c84776](https://github.com/Lucypigr/Game-bridge2-tower/commit/8f4bf7c847766fb504d680a916a78341725094ba)，[Pages 49141045521](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49141045521) build/deploy success；遠端Godot 4.4.1、3,093項新測試及11套既有回歸通過（polish 525項、六攻1184ms、換層455ms）、63張實際渲染截圖及Web匯出成功。[version.json](https://lucypigr.github.io/Game-bridge2-tower/version.json) 確認1.19.0及該SHA；index.html/wasm/pck/favicon.png/favicon.ico HTTP 200。正式截圖：[試煉](https://lucypigr.github.io/Game-bridge2-tower/releases/8f4bf7c84776/law_list-preview.png)、[種族](https://lucypigr.github.io/Game-bridge2-tower/releases/8f4bf7c84776/law_runes-preview.png)、[地形](https://lucypigr.github.io/Game-bridge2-tower/releases/8f4bf7c84776/law_terrain-preview.png)、[敵技說明](https://lucypigr.github.io/Game-bridge2-tower/releases/8f4bf7c84776/law_enemy-preview.png)、[Boss受控第二階段](https://lucypigr.github.io/Game-bridge2-tower/releases/8f4bf7c84776/law_boss-preview.png)，均下載目視。
- [正式 Chrome 49141045485](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49141045485) completed/success，540×960實際觸控七組回歸通過：舊挑戰移珠／重載（盤面差值3.6554、恢復0.0）、養成與潛能、神器、結算返回、第四章、新系列召喚編隊開場CD與受控技能施放、法則試煉以畫面合法路線觸控5回合通關／結算／重載。正式瀏覽器日誌無HTTP 4xx/5xx、request failed或page error。[實際瀏覽器截圖與證據](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49141045485/artifacts/16687891736)。未進行iPhone真機或真人試玩。

## V1.20.0｜關卡難度重製、進階敵技與奇幻介面（2026-12-14，台灣）
- 基準：main V1.19.0 `27074d0`，Godot 4.4.1；120 張角色資料逐位元相同，原有敵人攻擊、防禦、攻擊週期、獎勵及關卡 ID 保留。新手教學不改。
- 玩家可見：主線逐章增加生命、傳承與極限重配盾、塔/迴廊 HP 成長；首消與有效 Combo 分開顯示、即時有效 Combo 攻擊加成依舊式倍率。新增屬性傷害、指定雙/三色、指定強化符石、有效 Combo、獨立首回合試煉、直傷抗性。7/8 首消試煉提供可重現盤面路線，首回合失敗不永久鎖關；沿用原有法則、種族與地形。
- 受控輸出探勘（非真人）：10 回合平均新手 Lv1 3,087、單水 Lv35 32,003、神族 Lv60 30,944、多色 Lv50 36,211、高階 Lv85 82,871。相同盤面策略的 M01 3→3 回合、M08 6→7、M13 6→13、M16 13→44、X05 17→38，五隊皆勝。極限 X05 大幅加血的首版讓機械隊失敗，故調降；最終機械 43 回合、獸族 35 回合通關。塔 7 隊均通過 50 層。法則試煉前四關維持，LAW05 後兩階 1.2 倍，避免破壞已驗證的解盾節奏。
- HP（含同樓層敵人及階段）：M01 1,580→2,586；M08 19,450→42,140；M13 63,000→331,000；M16 218,000→1,195,000；X05 726,400→1,982,100。倍率是實戰校準結果，不機械套用初始範圍。
- 美術：Amompharetus CC0 奇幻套件、Kenney CC0 RPG UI、Lorc CC BY 3.0 圖示實際下載、匯入及共用 9-slice；保留原有手繪角色素材，授權詳見 ASSET_CREDITS.md。舊版正式截圖存在 docs/v120-before（不納入 Web PCK）。
- 驗證：Godot 4.4.1 headless import、全部 12 套既有測試及 V1.20 專屬 712 檢查已通過；受控探勘及 Web 匯出成功。既有退出時 resource leak 訊息非測試失敗。GitHub Actions、正式 Pages 與手機瀏覽器於發布後核對；iPhone 實機未測。

- 修正極限 X04 首回合 8 Combo 路線與冰凍衝突：將路線上的冰凍移至非路線正常格，保留三粒冰凍；X03/X04 各80 RNG 種子均具可行路線。另驗證全部16個7/8 Combo 原始盤面（32斷言）。

- 正式發布確認：V1.20.0 `4d041819c381615214c1bd4dfe6cf5d96d474463`，https://lucypigr.github.io/Game-bridge2-tower/ 的 version.json 已確認，正式23項必要資源與畫面 HTTP 200。[建置與部署 Actions](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49160044032) 建置成功、平台部署重試成功。完整實際截圖保留獨立附件，公開預覽壓縮後套件 76.4 MB；正式 PCK 50.507 MB。Python 3.12 固定版本避免工具相容性問題。
- 驗證證據：[docs/V120-VERIFICATION.md](docs/V120-VERIFICATION.md) 含44個關卡生命值表、九組前後實際比較圖、三尺寸 Chrome 真實8 Combo +140%、原始64張Godot 截圖附件。滿等四階昇華＋合法技能滿級＋終焉神核12回合受控平均207,477、最高499,295。正式 Chrome Actions 全部8項實際流程通過（49160044060，正式提交4d04181，未見HTTP 4xx/5xx、請求失敗或頁面錯誤）；iPhone 真機未測。

## 2026-12-14 — V1.21.0｜正式級奇幻 UI、卡面與戰鬥視覺升級
- 基準 main 230d9b63e96e7e3e8543c4ee2eb808c63c4acee6，Godot 4.4.1、手機直式、6×5 盤面與原有 120 張角色數值／技能、關卡、共鳴、神器、存檔 schema 保持。
- 主畫面大立繪、主塔背景、資源及隊長等級/經驗、限定副本與法則試煉捷徑；角色網格加稀有度、隊伍識別，詳情大圖及捲動、全屏立繪；冒險圖像、戰鬥敵圖與符石光影、技能及黑金框、召喚主視覺、十連與略過演出及結算更新。十連連續執行既有召喚規則、檢查候選數與資源，首抽免費，機率與單抽消耗不變。
- AI 原創 20 張卡面 BG/CE/WB/OL 各 5 張；兩張 OpenGameArt CC0 背景實際下載並接線；120 卡清單與舊縮圖審查在 `data/card_art_manifest.json`、`docs/V121-ART-AUDIT.csv`、`docs/v121-evidence/card-art-comparison.jpg`，授權見 ASSET_CREDITS.md。
- Godot 4.4.1 本地舊版 14 組測試 (board, advanced, interaction, resonance, adventure, legacy, challenge, growth, artifact, polish, gods, law, balance20, balance20_probe) exit 0。新測試與 Web 匯出結果見驗收補記。
- GitHub Actions 加入 10 種新舊實際 Godot 截圖比較、十連截圖，手機 390×844、360×780 網頁操作；正式部署及截圖要等遠端結果。未宣稱實機 iPhone 或未執行的圖形驗收通過。
- 不新增商店、玩家帳號等級、鎖定等遊戲機制；顯示既有角色等級與狀態。原 JewelSaviorFREE 報告連結 404 待處理。
- 本地驗收補記：新 UI 410 項展示/操作/素材檢查 PASS；Godot 4.4.1 重新匯入、Web release export exit 0。新增立繪與戰鬥圖保留獨立縮圖，明確設定 Godot lossy 0.85 匯入，Web PCK 50,507,008 → 55,029,504 bytes（+8.95%），未提交原始 PNG 或完整素材 ZIP。既有 Godot 退出資源警告仍存在，退出碼 0。遠端實際畫面與手機瀏覽器檢查待 CI。
- 遠端發布補記：本次 [程式提交 b3ee851](https://github.com/Lucypigr/Game-bridge2-tower/commit/b3ee851738a4b0415a23659ca11ec2bf1b16ec21)；[Godot Actions 49333484431](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49333484431) build / deploy success，14 組測試及新 UI 410 項通過；64 張既有、21 張新增真實 Godot 540×960 截圖擷取成功，無 GDScript 錯誤。正式 version.json 與 55,029,392-byte PCK HTTP 200 已核對 1.21.0 及該 SHA。10 組新舊畫面、十連與卡面比較均可於正式站下載；逐張原卡縮圖補詳細審查。完整索引及限制見 [V121-VERIFICATION.md](docs/V121-VERIFICATION.md)。540×960 正式 Chrome 8 項原有實際觸控流程全 PASS；初次測試新 390×844 十連因測試座標未扣除留黑區域而失敗（沒有遊戲存檔變動）；[測試修正 6e892e0](https://github.com/Lucypigr/Game-bridge2-tower/commit/6e892e0246817eafd4926cc318166058055aa118)，[重測 49336779027](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49336779027) success，同一正式發布 SHA 的 390×844 及 360×780 實際觸控十連、10 新卡/金幣驗證、角色詳情、全幅立繪畫面比較、reload 均 PASS。共 8 項舊流程＋2 種窄螢幕新流程通過。iPhone 真機與 FPS 未測。
