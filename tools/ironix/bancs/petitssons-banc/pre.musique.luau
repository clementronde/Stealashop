CLIENT_LIST = { "ChaseController", "MusicController", "HeistController", "TheftAlertController", "AnimationController" }
SOURCES["shared/Anim/MarkerSounds.luau"] = string.gsub(SOURCES["shared/Anim/MarkerSounds.luau"], 'game:GetService%("Debris"%)', '{ AddItem = function() end }')
