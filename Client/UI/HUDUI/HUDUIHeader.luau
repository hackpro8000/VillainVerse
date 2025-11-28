local HUDUIViewer = require(script.Parent.HUDUIViewer)

local HUDUIHeader = {}
HUDUIHeader.__index = HUDUIHeader

function HUDUIHeader.new(text : string?)
    local self = setmetatable({}, HUDUIHeader)

    self.Instance = HUDUIViewer:FromRef("TopCenter/HeaderText"):Clone()
    self.Instance.Parent = HUDUIViewer:FromRef("TopCenter/HeaderText").Parent
    self.Instance.Text = text or ""
    self.Instance.Visible = true
    
    return self
end

function HUDUIHeader:Destroy()
    setmetatable(self, nil)
    self.Instance:Destroy()
    self = nil
end

return HUDUIHeader
