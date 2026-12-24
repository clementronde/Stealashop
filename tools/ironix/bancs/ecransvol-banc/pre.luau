-- Banc ecransvol : compléments du faux Roblox (collé après bandeau2212/pre.luau : voit ISA, PROPS, Methods, games).
ISA.WorldModel = { "Model", "PVInstance" }
ISA.Humanoid, ISA.Animator, ISA.Animation = {}, {}, {}
ISA.ParticleEmitter, ISA.Sound = {}, ISA.Sound or {}
for class, extra in { WorldModel = {}, Humanoid = { Health = 100 }, Animator = {}, Animation = { AnimationId = "" }, ParticleEmitter = {} } do
	PROPS[class] = PROPS[class] or extra
end
PROPS.Model = PROPS.Model or {}
PROPS.Model.Archivable = true
PROPS.ViewportFrame.CurrentCamera = PROPS.ViewportFrame.CurrentCamera or NONE
PROPS.Camera = PROPS.Camera or {}
PROPS.Camera.FieldOfView = PROPS.Camera.FieldOfView or 70
PROPS.UIListLayout = PROPS.UIListLayout or {}
PROPS.UIListLayout.Padding = { Scale = 0, Offset = 0 }
TRACKS = {} -- animations jouées : { name, looped }
function Methods.LoadAnimation(self, animation)
	local track = { Looped = false }
	function track:Play()
		table.insert(TRACKS, { name = animation.Name, looped = self.Looped, animator = animation and self })
	end
	return track
end
-- L-1045 (WantedFade) : une affiche WANTED sort dans un CanvasGroup.
PROPS.Frame.SizeConstraint = PROPS.Frame.SizeConstraint or "Enum.SizeConstraint.RelativeXY"
if PROPS.CanvasGroup == nil then
	ISA.CanvasGroup = { "GuiObject", "GuiBase2d" }
	PROPS.CanvasGroup = table.clone(PROPS.Frame)
	PROPS.CanvasGroup.GroupTransparency = 0
end
THUMBNAILS = {}
function Methods.GetUserThumbnailAsync(_self, userId)
	table.insert(THUMBNAILS, userId)
	taskLib.wait(0.05)
	return `rbxthumb://{userId}`
end
TOPBAR = { Min = { X = 0, Y = 0 }, Max = { X = 1280, Y = 58 } } -- place libre de la barre de Roblox
local GuiServiceFake = setmetatable({}, {
	__index = function(_, key)
		return if key == "TopbarInset" then TOPBAR else nil
	end,
})
for side, old in table.clone(games) do
	games[side] = {
		GetService = function(_, name)
			return if name == "GuiService" then GuiServiceFake else old:GetService(name)
		end,
	}
end
