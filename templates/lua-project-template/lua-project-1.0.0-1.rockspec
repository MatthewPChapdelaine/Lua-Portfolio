package = "lua-project"
version = "1.0.0-1"
source = {
   url = "git://github.com/yourusername/lua-project"
}
description = {
   summary = "Lua project template",
   detailed = "A basic Lua project structure",
   homepage = "https://github.com/yourusername/lua-project",
   license = "MIT"
}
dependencies = {
   "lua >= 5.1"
}
build = {
   type = "builtin",
   modules = {
      main = "src/main.lua"
   },
   install = {
      bin = {
         "app.lua"
      }
   }
}
