function mockOutput(name)
 if name = "missing" then return invalid
 return name
end function
sub record(v)
 m.result = v
end sub
sub main()
 p = {config:{volume:15, quietMode:1}, video:{setVolume:record, setPcmAudioOutputs:acceptOutputs, setCompressedAudioOutputs:acceptOutputs}, apiRequest:{setUrl:record,asyncPostFromString:record},password:"mock",apiEndpoint:"mock",updateConfig:updateConfig,handleCommand:handleCommand}
 p.config = ParseJSON(FormatJSON(p.config))
 p.handleCommand("volumeUp")
 if p.video.result <> 16 then print "FAIL up"
 if ParseJSON(p.saved).volume <> 16 then print "FAIL saved volume"
 p.handleCommand("volumeDown")
 if p.video.result <> 15 then print "FAIL down"
 p.updateConfig("volume","20")
 p.updateConfig("quietMode","0.5")
 if p.video.result <> 10 then print "FAIL quiet"
 p.updateConfig("quietMode",".5")
 if p.video.result <> 10 then print "FAIL decimal"
 p.updateConfig("quietMode",1)
 for each v in [invalid,"bad","16x","",-1,101,true,{},[]]
   p.updateConfig("volume",v)
   if p.config.volume <> 20 then print "FAIL invalid volume"
 end for
 for each v in ["bad",2,-1,invalid]
   p.updateConfig("quietMode",v)
   if p.config.quietMode <> 1 then print "FAIL invalid quiet"
 end for
 p.updateConfig("volume",0)
 p.handleCommand("volumeDown")
 if p.video.result <> 0 then print "FAIL min"
 p.updateConfig("volume",100)
 p.config = ParseJSON(FormatJSON(p.config))
 p.handleCommand("volumeUp")
 if p.video.result <> 100 then print "FAIL max"
 p.configPoller = configPoller
 p.config.pollForConfigChanges = true
 p.config.onScreenSubtitlesActive = "false"
 p.config.downloadNewContent = false
 p.subtitler = {deactivate:noop}
 p.provisioned = "true"
 p.video.getPlaybackPosition = position
 p.duration = 30000
 p.configResponsePort = {getMessage:message, getResponseCode:ok, getString:payload}
 p.configPollingState = "waitingForResponse"
 p.configResponsePort.body = FormatJSON({volume:"40",quietMode:0.5})
 p.configPoller()
 if p.video.result <> 20 then print "FAIL poll"
 for each body in ["[]", "null", FormatJSON({volume:"bad",quietMode:2})]
   p.configResponsePort.body = body
   p.configPollingState = "waitingForResponse"
   p.configPoller()
   if p.configPollingState <> "waitingToPoll" then print "FAIL poll reset"
   if p.video.result <> 20 then print "FAIL bad poll"
 end for
 configureAudioOutputs(p,invalid)
 if p.audio <> invalid then print "FAIL default"
 configureAudioOutputs(p,{output:"hdmi"})
 if p.audio <> "hdmi" then print "FAIL scalar"
 if p.video.result <> "hdmi" then print "FAIL legacy API"
 configureAudioOutputs(p,{output:"spdif",mode:"compressed"})
 if p.audio <> "spdif" then print "FAIL passthrough"
 configureAudioOutputs(p,{output:["analog","hdmi"]})
 if p.audio.count() <> 2 then print "FAIL dual"
 if p.audio[0] <> "analog" or p.audio[1] <> "hdmi" then print "FAIL connectors"
 configureAudioOutputs(p,{output:["analog","missing"]})
 if p.audio.count() <> 2 then print "FAIL partial"
 print "PASS"
end sub
function acceptOutputs(outputs)
 m.result = outputs
 return true
end function
sub noop()
end sub
function position()
 return 5000
end function
function message()
 return m
end function
function ok()
 return 200
end function
function payload()
 return m.body
end function
