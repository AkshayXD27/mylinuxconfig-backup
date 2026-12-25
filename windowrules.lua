-- Translucent VS Code / Code - OSS window, matching Kitty's look.
hl.window_rule({
  match = { class = "^(code|code-oss|Code)$" },
  opacity = "0.57 override 0.57 override",
})
