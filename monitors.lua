hl.monitor({
  output = "eDP-1",
  mode = "1920x1080@60",
  position = "0x0",
  scale = 1.0,
})

hl.monitor({
  output = "HDMI-A-1",
  mode = "1920x1080@120",
  position = "1920x0",
  scale = 1.0,
})

local function autofit(monitor)
  if monitor and monitor.name then
    hl.exec_cmd("~/.local/bin/hypr-autofit-monitor '" .. monitor.name .. "'")
  end
end

hl.on("monitor.added", autofit)

hl.on("hyprland.start", function()
  for _, m in ipairs(hl.get_monitors()) do
    autofit(m)
  end
end)
