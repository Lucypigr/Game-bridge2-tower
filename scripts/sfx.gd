extends RefCounted
# Original synthetic, short game cues. No third-party recordings.
const RATE=22050

static func build() -> Dictionary:
	var bank={}
	bank.pick=_tone(0.09,540,880,0.06)
	bank.swap=_tone(0.07,380,690,0.04)
	bank.match=_tone(0.18,740,1120,0.10)
	bank.drop=_tone(0.16,240,100,0.25)
	bank.attack=_tone(0.23,300,115,0.40)
	bank.attack_0=_tone(0.24,520,170,0.28)
	bank.attack_1=_tone(0.23,210,90,0.65)
	bank.attack_2=_tone(0.23,360,140,0.4)
	bank.attack_3=_tone(0.24,880,660,0.08)
	bank.attack_4=_tone(0.25,165,72,0.28)
	bank.heal=_tone(0.34,440,880,0.02)
	bank.hurt=_tone(0.26,160,60,0.63)
	bank.victory=_tone(0.70,440,880,0.01,true)
	bank.defeat=_tone(0.60,300,110,0.03,true)
	return bank

static func _tone(seconds: float, start: float, end: float, noise: float, notes: bool=false) -> AudioStreamWAV:
	var count=roundi(seconds*RATE)
	var data=PackedByteArray()
	data.resize(count*2)
	var phase=0.0
	var seed_value=17
	var filtered=0.0
	for i in range(count):
		var t=float(i)/RATE
		var p=t/seconds
		var frequency=lerpf(start,end,p)
		if notes:
			frequency=lerpf(start,end,floorf(p*4.0)/3.0)
		phase+=TAU*frequency/RATE
		seed_value=(seed_value*16807)%2147483647
		var sample_noise=float(seed_value)/1073741823.5-1.0
		filtered=lerpf(filtered,sample_noise,0.35)
		var envelope=minf(1.0,t/0.009)*pow(1.0-p,1.8)
		var waveform=(sin(phase)*0.72+sin(phase*2.0)*0.20+sin(phase*3.0)*0.08)*(1.0-noise)+filtered*noise
		data.encode_s16(i*2,roundi(clampf(waveform*envelope*0.82,-1,1)*32767))
	var stream=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=RATE
	stream.stereo=false
	stream.data=data
	return stream
