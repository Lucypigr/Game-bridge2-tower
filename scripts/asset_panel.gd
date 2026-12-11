extends Node

var assets
var callback
var window_ref
var opened=false

const PANEL_JS = """
window.relicAssetPanel = function(cb){
 const old=document.getElementById('relic-assets'); if(old) old.remove();
 const p=document.createElement('section'); p.id='relic-assets';
 Object.assign(p.style,{position:'fixed',inset:'0',zIndex:'10000',background:'#101b2d',color:'#f5f0df',overflowY:'auto',padding:'24px',font:'16px system-ui',boxSizing:'border-box',touchAction:'pan-y'});
 const add=(tag,text)=>{const el=document.createElement(tag);if(text)el.textContent=text;p.append(el);return el};
 const h=add('h2','自訂素材 / Local assets');
 const explain=add('p','只匯入你有權使用的 PNG、JPG、WebP、WAV、MP3、OGG 或 JSON。素材僅在目前網頁記憶體中，重新載入即清除，不會上傳。');
 const msg=add('p','素材預設關閉。');
 msg.setAttribute('role','status');
 const style=el=>Object.assign(el.style,{display:'block',width:'100%',maxWidth:'420px',padding:'12px',margin:'12px 0',fontSize:'16px',boxSizing:'border-box'});
 const target=add('select');style(target);
 for(const [v,t] of [['portrait','卡面'],['icon','角色頭像'],['skill_icon','技能圖示（預留）'],['sound','音效'],['pack','JSON 批次匯入']]) target.add(new Option(t,v));
 const id=add('select');style(id);
 const file=add('input');file.type='file';style(file);
 const events=[['pick','拿起'],['swap','交換'],['match','消除'],['drop','掉落'],['attack','攻擊'],['heal','治療'],['hurt','受傷'],['victory','勝利'],['defeat','失敗']];
 const cards=[['W001','水'],['F001','火'],['G001','木'],['L001','光'],['D001','暗'],['W002','水・支援']];
 function refresh(){ const t=target.value;id.replaceChildren();for(const [v,l] of t==='sound'?events:cards)id.add(new Option(l+' / '+v,v));id.style.display=t==='pack'?'none':'block';file.accept=t==='pack'?'.json,application/json':t==='sound'?'.wav,.mp3,.ogg':'.png,.jpg,.jpeg,.webp';file.value='';}
 target.onchange=refresh;refresh();
 let busy=false;
 const lock=on=>{busy=on;file.disabled=on;target.disabled=on;id.disabled=on;};
 file.onchange=async()=>{const f=file.files[0];if(!f||busy)return;const kind=target.value;const slot=id.value;const cap=kind==='pack'?12*1024*1024:2*1024*1024;if(f.size>cap){msg.textContent='檔案太大';return;}const fmt=(f.name.split('.').pop()||'').toLowerCase();lock(true);
 try{const data=await new Promise((resolve,reject)=>{const reader=new FileReader();reader.onload=()=>resolve(String(reader.result).split(',')[1]);reader.onerror=reject;reader.readAsDataURL(f);});cb('import',kind,slot,fmt,data);}catch(e){msg.textContent='讀取失敗';}finally{lock(false);file.value='';}};
 const button=(label,action)=>{const b=add('button',label);style(b);b.onclick=()=>{if(!busy)cb(action);};return b;};
 const toggle=button('啟用 / 關閉自訂素材','toggle');
 button('試聽選取的音效','preview').onclick=()=>{if(!busy&&target.value==='sound')cb('preview',id.value);};
 button('清除本次自訂素材','clear');
 button('返回遊戲','close');
 window.relicAssetStatus=(text,enabled)=>{msg.textContent=text;toggle.textContent=enabled?'關閉自訂素材':'啟用自訂素材';};
 document.body.append(p);
};
"""

func show_panel() -> void:
	if not OS.has_feature("web") or opened:
		return
	opened=true
	JavaScriptBridge.eval(PANEL_JS,true)
	window_ref=JavaScriptBridge.get_interface("window")
	callback=JavaScriptBridge.create_callback(_receive)
	window_ref.relicAssetPanel(callback)
	_status("目前素材狀態")

func _status(message: String) -> void:
	if opened:
		window_ref.relicAssetStatus(message,assets.enabled)

func _receive(args: Array) -> void:
	if args.is_empty():
		return
	match str(args[0]):
		"close":
			JavaScriptBridge.eval("document.getElementById('relic-assets')?.remove();",true)
			opened=false
		"toggle":
			assets.enabled=not assets.enabled
			if not assets.enabled:
				get_parent().stop_asset_sounds()
			_status("自訂素材已啟用" if assets.enabled else "自訂素材已關閉")
		"clear":
			assets.clear()
			get_parent().stop_asset_sounds()
			_status("已清除本次素材")
		"preview":
			if args.size()==2:
				get_parent().play_asset_sound(str(args[1]))
				_status("試聽選取音效（請先啟用素材）")
		"import":
			if args.size()!=5:
				return
			var kind=str(args[1])
			var encoded=str(args[4])
			var cap=assets.MAX_JSON if kind=="pack" else assets.MAX_BYTES
			if encoded.length()>cap*4/3+4:
				_status("檔案太大")
				return
			var bytes=Marshalls.base64_to_raw(encoded)
			var ok=assets.import_pack(bytes) if kind=="pack" else assets.import_one(kind,str(args[2]),str(args[3]),bytes)
			_status("匯入成功；請啟用素材" if ok else "匯入失敗：請檢查格式、大小或 JSON")
