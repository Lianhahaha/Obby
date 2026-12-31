--!strict

-- The black opening goes up first, so nobody watches the land being built.
require(script.Parent.Hud).run()
while not workspace:GetAttribute("Ready") do
	task.wait(0.05)
end

require(script.Parent.Settings).run()
require(script.Parent.Ease).run()
require(script.Parent.Crowd).run()
require(script.Parent.Look).run()
require(script.Parent.Sleigh).run()
require(script.Parent.Sky).run()
require(script.Parent.Gate).run()
require(script.Parent.Move).run()
require(script.Parent.Nature).run()
require(script.Parent.Bridges).run()
require(script.Parent.Wings).run()
require(script.Parent.Fairies).run()
require(script.Parent.Square).run()
require(script.Parent.Pocket).run()
require(script.Parent.Reader).run()
