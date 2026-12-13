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
