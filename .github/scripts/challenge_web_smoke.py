"""Isolated mobile-size production browser checkpoint smoke test."""
import io
import json
import os
import pathlib
import time
import urllib.request

from PIL import Image, ImageChops, ImageStat
from playwright.sync_api import sync_playwright

BASE = os.environ.get("SMOKE_BASE", "https://lucypigr.github.io/Game-bridge2-tower/")
KEY = "astral-relics-game-bridge2-profile-v1"
TARGET = os.environ.get("TARGET_VERSION", "1.21.0")
TARGET_SHA = os.environ.get("TARGET_SHA", "")
out = pathlib.Path("web-smoke")
out.mkdir(exist_ok=True)
# Deployment is a separate workflow; wait for the expected release, not the old site.
for _ in range(48):
    try:
        with urllib.request.urlopen(BASE + "version.json?smoke=" + str(time.time_ns()), timeout=15) as response:
            version = json.load(response)
        if version["version"] == TARGET and (not TARGET_SHA or version["commit"] == TARGET_SHA):
            break
    except Exception as error:
        print("Waiting for Pages:", error, flush=True)
    time.sleep(10)
else:
    raise AssertionError("Expected Pages version did not become available")
url = BASE + version["path"]
print("Testing", url, version["commit"], flush=True)
# Legacy v1 fixture created from the known six starters, no user data.
team = ["W001", "F001", "G001", "L001", "D001", "W002"]
fixture = dict(version=1, owned=team, team=team, leader=team[0], gold=0, clears=0,
               adventure_clears={f"M{i:02}": True for i in range(1, 9)})
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path=os.environ.get("CHROME", "/usr/bin/google-chrome"),
                                 headless=True, args=["--no-sandbox", "--disable-dev-shm-usage",
                                 "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"])
    context = browser.new_context(viewport={"width": 540, "height": 960}, device_scale_factor=1,
                                  is_mobile=True, has_touch=True)
    context.add_init_script(
        f"if (!localStorage.getItem({json.dumps(KEY)})) "
        f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(fixture))});")
    page = context.new_page()
    page.on("response", lambda response: print("HTTP",response.status,response.url,flush=True) if response.status>=400 else None)
    page.on("requestfailed", lambda request: print("REQUEST FAILED",request.url,request.failure,flush=True))
    page.on("pageerror", lambda err: print("PAGE ERROR", err, flush=True))
    page.on("console", lambda msg: print("CONSOLE", msg.type, msg.text[:800], flush=True)
            if msg.type in ("error", "warning") else None)

    def ready():
        page.locator("#status").wait_for(state="detached", timeout=150_000)
        page.wait_for_timeout(1700)
        assert page.locator("#canvas").is_visible(), "Godot canvas not visible"

    def position(x, y):
        rect = page.locator("#canvas").bounding_box()
        # Godot canvas_items preserves the logical 540x960 aspect ratio.
        scale = min(rect["width"] / 540, rect["height"] / 960)
        return (rect["x"] + (rect["width"] - 540 * scale) / 2 + x * scale,
                rect["y"] + (rect["height"] - 960 * scale) / 2 + y * scale)

    def tap(x, y):
        page.touchscreen.tap(*position(x, y))
        page.wait_for_timeout(450)

    def save():
        return page.evaluate(f"JSON.parse(localStorage.getItem({json.dumps(KEY)}))")

    def capture(name):
        return page.screenshot(path=str(out / f"{name}.png"))

    def phone_checks():
        global page
        # Additional V1.21 checks run in isolated saves at two common phone sizes.
        for size in [(390,844),(360,780)]:
            mobile = browser.new_context(viewport={"width":size[0],"height":size[1]},device_scale_factor=1,is_mobile=True,has_touch=True)
            v121_fixture=dict(fixture,gold=2000)
            mobile.add_init_script(f"if (!localStorage.getItem({json.dumps(KEY)})) localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(v121_fixture))});")
            page=mobile.new_page()
            page.on("pageerror",lambda err: print("PAGE ERROR",err,flush=True))
            page.goto(url,wait_until="domcontentloaded",timeout=90_000)
            ready()
            print("V1.21 phone canvas",size,page.locator("#canvas").bounding_box(), "summon tap",position(332,884),flush=True)
            home_png=capture(f"v121-home-{size[0]}x{size[1]}")
            tap(332,884)
            summon_png=capture(f"v121-pool-{size[0]}x{size[1]}")
            def delta(a,b):
                return sum(ImageStat.Stat(ImageChops.difference(Image.open(io.BytesIO(a)).convert("RGB"),Image.open(io.BytesIO(b)).convert("RGB"))).mean)/3
            assert delta(home_png,summon_png)>5,"Summon entry did not change screen"
            tap(420,780)
            page.wait_for_timeout(1000)
            batch=save()
            assert len(batch["owned"])==16 and batch["gold"]==1100, batch
            ten_png=capture(f"v121-ten-{size[0]}x{size[1]}")
            tap(65,390)
            detail_png=capture(f"v121-detail-{size[0]}x{size[1]}")
            assert delta(ten_png,detail_png)>5,"Card detail did not open"
            tap(140,180)
            enlarged_png=capture(f"v121-enlarged-{size[0]}x{size[1]}")
            assert delta(detail_png,enlarged_png)>5,"Full portrait did not open"
            tap(270,890)
            tap(463,47)
            page.reload(wait_until="domcontentloaded")
            ready()
            assert save()["owned"]==batch["owned"] and save()["gold"]==batch["gold"]
            mobile.close()
            print("PASS: V1.21 ten summon, card inspection, enlarged art, reload",size,flush=True)

    if os.environ.get("V121_PHONE_ONLY")=="1":
        phone_checks()
        browser.close()
        raise SystemExit(0)

    page.goto(url, wait_until="domcontentloaded", timeout=90_000)
    ready()
    tap(362, 178)
    tap(365, 106)
    capture("tower-menu")
    tap(396, 922)
    page.wait_for_function(f"JSON.parse(localStorage.getItem({json.dumps(KEY)})).challenge_run?.mode === 'tower'",
                           timeout=15_000)
    first = save()["challenge_run"]
    assert first["floor"] == 1 and first["cleared"] == 0 and len(first["state"]["cells"]) == 30
    page.wait_for_timeout(700)
    before = capture("tower-floor-before")
    # Choose an adjacent swap that cannot form a match on the checkpoint board.
    cells = first["state"]["cells"]
    def has_match(v):
        return any(v[r*6+c] == v[r*6+c+1] == v[r*6+c+2] for r in range(5) for c in range(4)) or any(
            v[r*6+c] == v[(r+1)*6+c] == v[(r+2)*6+c] for r in range(3) for c in range(6))
    pair = None
    for i in range(30):
        if i % 6 == 5 or cells[i] == cells[i+1]:
            continue
        trial = cells.copy()
        trial[i], trial[i+1] = trial[i+1], trial[i]
        if not has_match(trial):
            pair = i, i+1
            break
    assert pair is not None
    cdp = context.new_cdp_session(page)
    coords = [position(65 + (i % 6)*82, 511 + (i//6)*82) for i in pair]
    cdp.send("Input.dispatchTouchEvent", {"type":"touchStart","touchPoints":[{"x":coords[0][0],"y":coords[0][1]}]})
    cdp.send("Input.dispatchTouchEvent", {"type":"touchMove","touchPoints":[{"x":coords[1][0],"y":coords[1][1]}]})
    cdp.send("Input.dispatchTouchEvent", {"type":"touchEnd","touchPoints":[]})
    page.wait_for_timeout(2800)
    changed = capture("tower-floor-after-drag")
    assert save()["challenge_run"] == first, "In-progress turn overwrote floor-start checkpoint"
    page.reload(wait_until="domcontentloaded", timeout=90_000)
    ready()
    capture("resume-home")
    tap(270, 703)
    page.wait_for_timeout(700)
    after = capture("tower-floor-restored")
    assert save()["challenge_run"] == first, "Refresh changed persistent floor checkpoint"
    # The board region should be visibly restored, not merely present in storage.
    def board(data):
        return Image.open(io.BytesIO(data)).convert("RGB").crop((24, 470, 516, 878))
    delta_changed = sum(ImageStat.Stat(ImageChops.difference(board(before), board(changed))).mean)/3
    delta_restored = sum(ImageStat.Stat(ImageChops.difference(board(before), board(after))).mean)/3
    print("Board delta after touch:", delta_changed, "after reload:", delta_restored, flush=True)
    assert delta_changed > 0.5 and delta_restored < 1.0, "Touch did not change board or restored board differs"
    print("PASS: actual mobile-size Web touch, reload, localStorage, deterministic floor restoration", flush=True)
    # Independent synthetic max-level and low-level fixture, no user data.
    growth_fixture = dict(version=3, owned=team, team=team, leader=team[0], gold=3000, clears=0,
                          growth={cid:dict(level=1,xp=0,evolved=False) for cid in team},
                          presets=[dict(name=f"隊伍 {i+1}",team=team,leader=team[0],resonance="") for i in range(5)],
                          preset_index=0)
    cards = json.load(open("data/cards.json"))["cards"]
    cap = next(c["max_level"] for c in cards if c["id"]=="W001")
    growth_fixture["growth"]["W001"] = dict(level=cap,xp=0,evolved=True,ascension=3,valid_clears=15)
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(growth_fixture))})")
    page.reload(wait_until="domcontentloaded", timeout=90_000)
    ready()
    tap(208,884)
    tap(430,861)
    capture("ascension-before")
    tap(270,673)
    capture("ascension-attempt")
    page.wait_for_function(f"JSON.parse(localStorage.getItem({json.dumps(KEY)})).growth.W001.ascension === 4", timeout=15000)
    assert save()["gold"] == 2400
    capture("ascension-after")
    # Simulate the verified serverless trial completion through a new fixture,
    # not an assertion that a human completed the trial.
    after_ascension = save()
    after_ascension["growth"]["W001"]["awakened_trial"] = True
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(after_ascension))})")
    page.reload(wait_until="domcontentloaded", timeout=90_000)
    ready()
    tap(208,884)
    tap(430,861)
    tap(270,762)
    page.wait_for_function(f"JSON.parse(localStorage.getItem({json.dumps(KEY)})).growth.W001.potential === true")
    assert save()["gold"] == 1800
    tap(380,819)
    assert save()["growth"]["W001"]["branch"] == 1
    capture("potential-branch")
    page.reload(wait_until="domcontentloaded", timeout=90_000)
    ready()
    assert save()["growth"]["W001"]["branch"] == 1
    tap(208,884)
    # Select F001 via the second active team slot, independent of card page order.
    tap(144,150)
    tap(430,861)
    tap(270,444)
    assert save()["growth"]["F001"]["level"] > 1 and save()["gold"] < 1800
    capture("training-batch")
    print("PASS: mobile-size growth, ascension, potential, branch and reload",flush=True)
    # New synthetic old-save fixture: real UI equip, natural match charge,
    # cancel/activate and deterministic checkpoint recovery on production Web.
    artifact_fixture = save()
    artifact_fixture["adventure_clears"] = {f"M{i:02}": True for i in range(1,9)}
    artifact_fixture["challenge_run"] = {}
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(artifact_fixture))})")
    page.reload(wait_until="domcontentloaded", timeout=90_000)
    ready()
    assert len(save()["artifact_owned"]) == 5
    tap(208,884)
    tap(270,96)
    tap(270,386)
    capture("artifact-catalog")
    tap(104,181)
    tap(270,863)
    assert save()["presets"][0]["artifact"] == "AR01"
    tap(144,922)
    capture("artifact-team")
    tap(144,922)
    tap(144,922)
    tap(362,178)
    tap(365,106)
    tap(396,922)
    page.wait_for_function(f"JSON.parse(localStorage.getItem({json.dumps(KEY)})).challenge_run?.artifact?.id === 'AR01'", timeout=15000)
    artifact_start = save()
    assert artifact_start["challenge_run"]["state"]["artifact_energy"] == 0
    # Controlled floor-start fixture: exactly one more energy needed,
    # legal adjacent swap creates a water group. High HP prevents floor transition.
    run = artifact_start["challenge_run"]
    run["state"]["artifact_energy"] = 5
    run["state"]["cells"] = [(i%6 + i//6)%6 for i in range(30)]
    run["state"]["cells"][:6] = [0,0,1,0,4,5]
    run["state"]["marks"] = [0]*30
    run["config"]["hp"] = 100000
    run["config"]["period"] = 10
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(artifact_start))})")
    page.reload(wait_until="domcontentloaded", timeout=90_000)
    ready()
    tap(270,703)
    start_view = capture("artifact-floor-start")
    cdp = context.new_cdp_session(page)
    x,y=position(229,511)
    cdp.send("Input.dispatchTouchEvent",{"type":"touchStart","touchPoints":[{"x":x,"y":y}]})
    for px in (250,275,311):
        x,y=position(px,511)
        cdp.send("Input.dispatchTouchEvent",{"type":"touchMove","touchPoints":[{"x":x,"y":y}]})
        page.wait_for_timeout(90)
    cdp.send("Input.dispatchTouchEvent",{"type":"touchEnd","touchPoints":[]})
    page.wait_for_timeout(4500)
    charged=capture("artifact-charged")
    tap(435,344)
    capture("artifact-confirm")
    tap(159,646)
    cancelled=capture("artifact-cancelled")
    assert sum(ImageStat.Stat(ImageChops.difference(board(charged),board(cancelled))).mean)/3 < 1.0, "Cancelling modified board or failed to dismiss confirmation"
    tap(435,344)
    tap(381,646)
    page.wait_for_timeout(1000)
    cast=capture("artifact-cast")
    assert sum(ImageStat.Stat(ImageChops.difference(board(cancelled),board(cast))).mean)/3 > 0.5, "Artifact cast made no visible board change"
    assert save()["challenge_run"] == run, "Artifact cast overwrote checkpoint"
    page.reload(wait_until="domcontentloaded", timeout=90_000)
    ready()
    tap(270,703)
    restored_view=capture("artifact-restored")
    assert sum(ImageStat.Stat(ImageChops.difference(board(start_view),board(restored_view))).mean)/3 < 1.0
    assert save()["challenge_run"] == run
    print("PASS: mobile artifact equip, natural-match charge, cancel, cast, reload",flush=True)
    # End-to-end victory via real touch on a legal controlled last-floor checkpoint.
    finish_fixture = save()
    finish_run = finish_fixture["challenge_run"]
    finish_run["floor"] = 50
    finish_run["cleared"] = 49
    finish_run["config"]["hp"] = 1
    finish_run["config"]["defense"] = 0
    finish_run["config"]["guards"] = []
    finish_run["config"].pop("allies", None)
    finish_run["config"].pop("phases", None)
    finish_run["state"]["cells"] = [(i%6+i//6)%6 for i in range(30)]
    finish_run["state"]["cells"][:6] = [0,0,1,0,4,5]
    finish_run["state"]["marks"] = [0]*30
    finish_run["state"]["skill_cd"] = [3,4,5,6,7,8]
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(finish_fixture))})")
    page.reload(wait_until="domcontentloaded", timeout=90000)
    ready()
    tap(270,703)
    cooldown_view = capture("polish-cooldown")
    tap(270,32)
    enemy_view = capture("polish-enemy-detail")
    # The layer badge sits outside the detail panel. It must be dimmed by
    # the modal, not redrawn above it where it obscures the enemy skill.
    def badge_light(data):
        return sum(ImageStat.Stat(Image.open(io.BytesIO(data)).convert("RGB").crop((15,325,25,360))).mean)/3
    assert badge_light(enemy_view) < badge_light(cooldown_view)*0.65, "Floor HUD is above enemy detail"
    tap(270,735)
    cdp = context.new_cdp_session(page)
    x,y=position(229,511)
    cdp.send("Input.dispatchTouchEvent",{"type":"touchStart","touchPoints":[{"x":x,"y":y}]})
    for px in (250,275,311):
        x,y=position(px,511)
        cdp.send("Input.dispatchTouchEvent",{"type":"touchMove","touchPoints":[{"x":x,"y":y}]})
        page.wait_for_timeout(90)
    cdp.send("Input.dispatchTouchEvent",{"type":"touchEnd","touchPoints":[]})
    page.wait_for_function(f"Object.keys(JSON.parse(localStorage.getItem({json.dumps(KEY)})).challenge_run).length === 0", timeout=20000)
    page.wait_for_timeout(600)
    result = capture("polish-victory")
    gold = save()["gold"]
    assert save()["challenge_records"]["tower"]["highest"] == 50
    # The new bottom confirmation must return to the original home screen.
    page.touchscreen.tap(*position(270,900))
    page.touchscreen.tap(*position(270,900))
    page.wait_for_timeout(650)
    home = capture("polish-return-home")
    assert save()["gold"] == gold
    assert sum(ImageStat.Stat(ImageChops.difference(Image.open(io.BytesIO(result)).convert("RGB"),Image.open(io.BytesIO(home)).convert("RGB"))).mean)/3 > 8
    tap(270,703)
    capture("polish-fresh-battle")
    page.reload(wait_until="domcontentloaded", timeout=90000)
    ready()
    assert save()["gold"] == gold
    tap(110,178)
    tap(270,772)
    capture("polish-multi-enemy")
    tap(135,32)
    capture("polish-multi-enemy-detail")
    print("PASS: mobile real touch victory, full-screen result, rapid confirmation, home and reload",flush=True)
    # Use a synthetic old save that has cleared M12 but not M13.
    chapter_fixture = dict(version=1, owned=team, team=team, leader=team[0], gold=1000, clears=0,
                           adventure_clears={f"M{i:02}": True for i in range(1,13)})
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(chapter_fixture))})")
    page.reload(wait_until="domcontentloaded", timeout=90000)
    ready()
    def region_delta(a, b, rect):
        def crop(data):
            return Image.open(io.BytesIO(data)).convert("RGB").crop(rect)
        return sum(ImageStat.Stat(ImageChops.difference(crop(a),crop(b))).mean)/3
    tap(362,178)
    prior = capture("chapter4-before")
    tap(452,166)
    chapter = capture("chapter4-list")
    assert region_delta(prior, chapter, (24,205,516,725)) > 2
    tap(270,265)
    detail = capture("chapter4-detail")
    assert region_delta(chapter, detail, (24,205,516,725)) > 2
    tap(472,616)
    preview = capture("chapter4-floor-preview")
    assert region_delta(detail, preview, (24,461,516,636)) > 0.5
    tap(396,922)
    battle = capture("chapter4-battle")
    assert region_delta(preview, battle, (24,470,516,878)) > 3
    page.reload(wait_until="domcontentloaded", timeout=90000)
    ready()
    assert save()["adventure_clears"].get("M12") and not save()["adventure_clears"].get("M13")
    print("PASS: chapter four mobile touch, floor preview, battle entry and old-save reload",flush=True)
    # Actual new-pool summon, detail, equip and reload. Own the other four
    # expedition cards in a synthetic legacy save, so HM01 is deterministic.
    gods_fixture = dict(version=1, owned=team + ["HM02","HM03","HM04","HM05"],
                        team=team, leader=team[0], gold=1000, clears=0,
                        adventure_clears={f"M{i:02}": True for i in range(1,9)})
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(gods_fixture))})")
    page.reload(wait_until="domcontentloaded", timeout=90000)
    ready()
    tap(332,884)
    tap(144,123)
    tap(167,168)
    capture("gods-pools")
    tap(270,779)
    page.wait_for_timeout(1000)
    assert "HM01" in save()["owned"], "New expedition summon did not grant HM01"
    capture("gods-draw")
    tap(270,440)
    capture("gods-card-detail")
    tap(462,47)
    tap(378,867)
    capture("gods-album")
    tap(396,922)
    assert save()["team"][0]=="HM01", "New summon failed to equip"
    tap(144,922)
    tap(362,178)
    tap(365,106)
    tap(396,922)
    page.wait_for_function(f"JSON.parse(localStorage.getItem({json.dumps(KEY)})).challenge_run?.mode === 'tower'",timeout=15000)
    gods_start=save()
    assert gods_start["challenge_run"]["team"][0]=="HM01"
    assert gods_start["challenge_run"]["state"]["skill_cd"][0]>0
    # Isolated, controlled ready-skill checkpoint; actual activation uses touch.
    gods_start["challenge_run"]["state"]["skill_cd"][0]=0
    gods_start["challenge_run"]["state"]["cells"]=[(i%6+i//6)%6 for i in range(30)]
    gods_start["challenge_run"]["state"]["marks"]=[0]*30
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(gods_start))})")
    page.reload(wait_until="domcontentloaded",timeout=90000)
    ready()
    tap(270,703)
    before_skill=capture("gods-battle-before")
    tap(62,398)
    capture("gods-skill")
    tap(381,649)
    page.wait_for_timeout(1000)
    after_skill=capture("gods-battle-after")
    assert region_delta(before_skill,after_skill,(24,470,516,878))>0.5, "New card cast made no visible board change"
    page.reload(wait_until="domcontentloaded",timeout=90000)
    ready()
    assert save()["team"][0]=="HM01" and "HM01" in save()["owned"]
    assert save()["challenge_run"]==gods_start["challenge_run"]
    print("PASS: new series summon, card details, equip, opening CD, controlled ready-skill touch, save/reload",flush=True)
    # Live law trial: read the in-game route guide from the rendered canvas,
    # then perform genuine continuous touchscreen drags, never set battle HP.
    law_team=["IN01","IN02","IN03","IN04","IN05","GH01"]
    law_owned=team+law_team
    law_fixture=dict(version=3,owned=law_owned,team=law_team,leader=law_team[0],
                     gold=1000,clears=0,adventure_clears={f"M{i:02}":True for i in range(1,17)},
                     growth={cid:dict(level=(85 if cid in law_team else 1),xp=0,evolved=False) for cid in law_owned},
                     presets=[dict(name=f"隊伍 {i+1}",team=law_team,leader=law_team[0],resonance="") for i in range(5)],
                     preset_index=0)
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(law_fixture))})")
    page.reload(wait_until="domcontentloaded",timeout=90000)
    ready()
    tap(362,178)
    tap(458,43)
    capture("law-list")
    tap(270,265)
    capture("law-detail")
    tap(396,922)
    page.wait_for_timeout(1200)
    capture("law-runes")
    cdp=context.new_cdp_session(page)
    def read_route():
        tap(270,32)
        data=capture("law-enemy-help")
        im=Image.open(io.BytesIO(data)).convert("RGB")
        route=[]
        for step in range(20):
            ox=53+(step%10)*43
            oy=566+(step//10)*37
            cells=[]
            for cell in range(30):
                r,g,b=im.getpixel((ox+(cell%6)*5+2,oy+(cell//6)*5+2))
                if r<160 and g>220 and b>175: cells.append(cell)
            if not cells: break
            assert len(cells)==1,(step,cells)
            route.append(cells[0])
        assert len(route)>1, "Legal route guide unavailable"
        tap(270,739)
        return route
    def law_drag(route):
        coords=[position(65+82*(i%6),511+82*(i//6)) for i in route]
        cdp.send("Input.dispatchTouchEvent",{"type":"touchStart","touchPoints":[{"x":coords[0][0],"y":coords[0][1]}]})
        for x,y in coords[1:]:
            cdp.send("Input.dispatchTouchEvent",{"type":"touchMove","touchPoints":[{"x":x,"y":y}]})
            page.wait_for_timeout(55)
        cdp.send("Input.dispatchTouchEvent",{"type":"touchEnd","touchPoints":[]})
        page.wait_for_timeout(5500)
    for turn in range(16):
        if save()["adventure_clears"].get("LAW01"): break
        route=read_route()
        print("LAW TOUCH ROUTE",turn,route,flush=True)
        law_drag(route)
        capture(f"law-turn-{turn+1}")
    assert save()["adventure_clears"].get("LAW01"), "Actual law trial failed to settle"
    result_image=capture("law-result")
    rewarded=save()["gold"]
    tap(270,899)
    home_image=capture("law-home")
    assert region_delta(result_image,home_image,(24,24,516,700))>5, "Result confirm did not return to the tower"
    assert save()["gold"]==rewarded, "Result confirm changed rewards"
    page.reload(wait_until="domcontentloaded",timeout=90000)
    ready()
    assert save()["adventure_clears"].get("LAW01") and save()["gold"]==rewarded
    print("PASS: law trial, rendered route guide, actual touchscreen clears, settlement and save reload",flush=True)
    # New V1.20 first-turn trial: use the rendered path, including relocated ice.
    page.evaluate(f"localStorage.setItem({json.dumps(KEY)}, {json.dumps(json.dumps(law_fixture))})")
    page.reload(wait_until="domcontentloaded", timeout=90000)
    ready()
    tap(362,178)
    tap(238,106)
    tap(270,655)
    capture("v120-extreme-detail")
    tap(396,922)
    page.wait_for_timeout(1200)
    capture("v120-first-turn")
    tap(270,32)
    puzzle=Image.open(io.BytesIO(capture("v120-first-turn-guide"))).convert("RGB")
    route=[]
    for step in range(30):
        ox=53+(step%10)*43
        oy=535+(step//10)*37
        cells=[]
        for cell in range(30):
            r,g,b=puzzle.getpixel((ox+(cell%6)*5+2,oy+(cell//6)*5+2))
            if r<160 and g>220 and b>175: cells.append(cell)
        if not cells: break
        assert len(cells)==1,(step,cells)
        route.append(cells[0])
    assert len(route)>1,"First-turn puzzle route unavailable"
    tap(270,739)
    coords=[position(65+82*(i%6),511+82*(i//6)) for i in route]
    cdp.send("Input.dispatchTouchEvent",{"type":"touchStart","touchPoints":[{"x":coords[0][0],"y":coords[0][1]}]})
    for x,y in coords[1:]:
        cdp.send("Input.dispatchTouchEvent",{"type":"touchMove","touchPoints":[{"x":x,"y":y}]})
        page.wait_for_timeout(55)
    cdp.send("Input.dispatchTouchEvent",{"type":"touchEnd","touchPoints":[]})
    page.wait_for_timeout(900)
    capture("v120-real-combo")
    page.wait_for_timeout(5500)
    capture("v120-after-combo")
    print("PASS: V1.20 actual first-turn route touch over frozen board",route,flush=True)
    for size in [(390,844),(360,780)]:
        page.set_viewport_size({"width":size[0],"height":size[1]})
        page.wait_for_timeout(500)
        assert page.locator("#canvas").is_visible()
        capture(f"v120-mobile-{size[0]}x{size[1]}")
    phone_checks()
    browser.close()
