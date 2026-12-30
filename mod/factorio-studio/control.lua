-- 場面 (scene.lua) を組み、決まった間隔でゲーム画面を script-output/capture/ に書き出す。
-- 画面なしで動かすと撮影はされず、場面の流れだけを確かめられる。
local scene = require("scene")
local SIZE = scene.size or {640, 640}
local ZOOM = scene.zoom or 1
local POSITION = scene.position or {0, 0}
local EVERY = scene.every or 9
local START, STOP = scene.start or 60, scene.stop or 600
local RADIUS = scene.radius or 32  -- 更地にして床を敷く範囲 (タイル)

local function prepare()
  local s, force = game.surfaces[1], game.forces.player
  s.request_to_generate_chunks({0, 0}, math.ceil(RADIUS / 32) + 1)
  s.force_generate_chunk_requests()
  for _, e in pairs(s.find_entities()) do e.destroy() end
  s.destroy_decoratives{}
  s.always_day = true
  local tiles = {}
  for x = -RADIUS, RADIUS - 1 do
    for y = -RADIUS, RADIUS - 1 do tiles[#tiles + 1] = {name = scene.tile or "grass-1", position = {x, y}} end
  end
  s.set_tiles(tiles)
  force.research_all_technologies()
  local function place(name, x, y)
    return s.create_entity{name = name, position = {x, y}, force = force, raise_built = true}
  end
  scene.build(s, force, place)
end

script.on_init(function()
  if remote.interfaces.freeplay then
    remote.call("freeplay", "set_skip_intro", true)
    remote.call("freeplay", "set_disable_crashsite", true)
  end
  prepare()
  storage.start, storage.frame = game.tick, 0
end)

-- 作業者の姿を写さない。
local function hide(player)
  local character = player.character
  player.set_controller{type = defines.controllers.god}
  if character then character.destroy() end
end
script.on_event(defines.events.on_player_created, function(e) hide(game.get_player(e.player_index)) end)

script.on_event(defines.events.on_tick, function()
  local t = game.tick - storage.start
  local s = game.surfaces[1]
  if t == 1 then for _, player in pairs(game.players) do hide(player) end end
  local action = scene.at and scene.at[t]
  if action then action(s) end
  if scene.report and t % 120 == 0 and t <= STOP then log("STUDIO t" .. t .. " " .. scene.report(s)) end
  if t >= START and t < STOP and (t - START) % EVERY == 0 then
    storage.frame = storage.frame + 1
    game.take_screenshot{surface = s, position = POSITION, resolution = SIZE, zoom = ZOOM,
      path = ("capture/f%04d.png"):format(storage.frame), show_gui = false, show_entity_info = false,
      anti_alias = true, daytime = 0, hide_clouds = not scene.clouds, hide_fog = not scene.clouds}
  end
  if t == STOP then
    game.set_wait_for_screenshots_to_finish()
  elseif t == STOP + 30 then
    helpers.write_file("capture/done.txt", tostring(storage.frame))
  end
end)
