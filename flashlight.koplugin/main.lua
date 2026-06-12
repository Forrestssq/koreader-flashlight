--[[--
Flashlight plugin for KOReader.

Shows a fully white screen with the frontlight set to maximum brightness,
so the device can be used as a flashlight. A "Close" button is shown in
the center of the screen; on devices with multitouch it can also be
closed with a two-finger swipe down.
--]]

local Blitbuffer = require("ffi/blitbuffer")
local Button = require("ui/widget/button")
local CenterContainer = require("ui/widget/container/centercontainer")
local Device = require("device")
local Dispatcher = require("dispatcher")
local FrameContainer = require("ui/widget/container/framecontainer")
local Geom = require("ui/geometry")
local GestureRange = require("ui/gesturerange")
local InputContainer = require("ui/widget/container/inputcontainer")
local Size = require("ui/size")
local UIManager = require("ui/uimanager")
local WidgetContainer = require("ui/widget/container/widgetcontainer")
local _ = require("gettext")
local Screen = Device.screen

local FlashlightWidget = InputContainer:extend{
    covers_fullscreen = true,
}

function FlashlightWidget:init()
    self.dimen = Geom:new{
        x = 0, y = 0,
        w = Screen:getWidth(),
        h = Screen:getHeight(),
    }

    if Device:isTouchDevice() then
        self.ges_events = {
            TwoFingerSwipe = {
                GestureRange:new{
                    ges = "two_finger_swipe",
                    range = self.dimen,
                },
            },
        }
    end
    if Device:hasKeys() then
        self.key_events = {
            Close = { { Device.input.group.Back } },
        }
    end

    local close_button = Button:new{
        text = _("Close"),
        radius = Size.radius.window,
        bordersize = Size.border.button,
        padding = Size.padding.large,
        show_parent = self,
        callback = function()
            self:close()
        end,
    }

    self[1] = FrameContainer:new{
        background = Blitbuffer.COLOR_WHITE,
        bordersize = 0,
        padding = 0,
        margin = 0,
        CenterContainer:new{
            dimen = self.dimen:copy(),
            close_button,
        },
    }

    -- Crank the frontlight up to its maximum, remembering the previous
    -- state so it can be restored when the flashlight is closed.
    if Device:hasFrontlight() then
        self.powerd = Device:getPowerDevice()
        self.saved_fl_off = self.powerd:isFrontlightOff()
        self.saved_fl_intensity = self.powerd.fl_intensity
        self.powerd:turnOnFrontlight()
        self.powerd:setIntensity(self.powerd.fl_max)
    end
    -- Don't let the device go into standby while the flashlight is on.
    if UIManager.preventStandby then
        UIManager:preventStandby()
    end
end

function FlashlightWidget:close()
    UIManager:close(self)
end

function FlashlightWidget:onShow()
    UIManager:setDirty(self, "full")
    return true
end

function FlashlightWidget:onCloseWidget()
    if self.powerd then
        if self.saved_fl_off then
            self.powerd:turnOffFrontlight()
        else
            self.powerd:setIntensity(self.saved_fl_intensity)
        end
    end
    if UIManager.allowStandby then
        UIManager:allowStandby()
    end
    UIManager:setDirty(nil, "full")
end

-- Triggered by the Back key on devices with physical keys.
function FlashlightWidget:onClose()
    self:close()
    return true
end

function FlashlightWidget:onTwoFingerSwipe(arg, ges)
    if ges.direction == "south" then
        self:close()
    end
    return true
end

local Flashlight = WidgetContainer:extend{
    name = "flashlight",
    is_doc_only = false,
}

function Flashlight:onDispatcherRegisterActions()
    Dispatcher:registerAction("flashlight_show", {
        category = "none",
        event = "ShowFlashlight",
        title = _("Flashlight"),
        general = true,
    })
end

function Flashlight:init()
    self:onDispatcherRegisterActions()
    self.ui.menu:registerToMainMenu(self)
end

function Flashlight:addToMainMenu(menu_items)
    menu_items.flashlight = {
        text = _("Flashlight"),
        sorting_hint = "tools",
        callback = function()
            self:onShowFlashlight()
        end,
    }
end

function Flashlight:onShowFlashlight()
    UIManager:show(FlashlightWidget:new{}, "full")
    return true
end

return Flashlight
