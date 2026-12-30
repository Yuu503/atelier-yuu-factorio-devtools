-- 各 MOD の窓口から時間を集めて、画面の窓、ログ、画面内の板に出す。
local addon = require("addon")
local WINDOW = 60
local PREFIX = "factorio-profiler/"

-- --instrument-mod を付けずに起動した普段のゲームでは、何も出さない。
local function instrumented()
  return remote.interfaces[PREFIX .. script.mod_name] ~= nil
end

local function collect()
  local rows = {}
  for interface in pairs(remote.interfaces) do
    if interface:sub(1, #PREFIX) == PREFIX then
      local result = remote.call(interface, "take", WINDOW)
      if #result.handlers > 0 then
        result.mod = interface:sub(#PREFIX + 1)
        rows[#rows + 1] = result
      end
    end
  end
  table.sort(rows, function(a, b) return a.mod < b.mod end)
  return rows
end

-- 全ての面を探すので、大きい工場では重い。窓では自動で呼ばず、/profiler count の時だけにする。
local function counts()
  local list = {}
  for _, item in ipairs(addon.counts or {}) do
    local n = 0
    if prototypes.entity[item[2]] then  -- 対象の MOD が入っていない時は飛ばす
      for _, surface in pairs(game.surfaces) do n = n + surface.count_entities_filtered{name = item[2]} end
      list[#list + 1] = {item[1], n}
    end
  end
  return list
end

-- 1 行ずつの LocalisedString にする。counted は counts() の結果。
local function lines(rows, detail, only, counted)
  local out = {}
  for _, row in ipairs(rows) do
    if not only or only[row.mod] then
      out[#out + 1] = {"", row.mod, "  ", row.total}
      if detail then
        for _, h in ipairs(row.handlers) do
          out[#out + 1] = {"", "    ", h.name, " x" .. h.calls .. "  ", h.timer}
        end
      end
    end
  end
  for _, c in ipairs(counted or {}) do out[#out + 1] = {"", c[1], ": " .. c[2]} end
  return out
end

local function show(player, rows)
  local view = storage.view[player.index] or {open = true, detail = false}
  storage.view[player.index] = view
  local frame = player.gui.screen["factorio-profiler"]
  if not view.open then
    if frame then frame.destroy() end
    return
  end
  if not frame then
    frame = player.gui.screen.add{type = "frame", name = "factorio-profiler", direction = "vertical",
      caption = "Factorio Profiler (ms/tick)"}
    frame.location = {10, 60}
    frame.add{type = "flow", name = "body", direction = "vertical"}
  end
  local body = frame.body
  body.clear()
  local out = lines(rows, view.detail, nil, storage.counted)
  if addon.counts then
    out[#out + 1] = storage.counted and ("tick " .. storage.counted_at .. " の数 (/profiler count で数え直す)")
      or "数は /profiler count で数える"
  end
  for _, line in ipairs(out) do
    local label = body.add{type = "label"}
    label.caption = line  -- LuaProfiler は add の引数には渡せない
  end
end

local function redraw(board, rows)
  local surface = game.surfaces[board.surface]
  local text = lines(rows, board.detail, board.only, counts())  -- 板は撮影の小さな地図で使う
  for i, line in ipairs(text) do
    local object = board.objects[i]
    if object and object.valid then
      object.text = line
    else
      board.objects[i] = rendering.draw_text{surface = surface, text = line, color = {1, 1, 1},
        target = {board.position[1], board.position[2] + (i - 1) * board.scale * 0.6}, scale = board.scale,
        use_rich_text = false}
    end
  end
  for i = #board.objects, #text + 1, -1 do
    if board.objects[i].valid then board.objects[i].destroy() end
    board.objects[i] = nil
  end
end

local function init()
  storage.view = storage.view or {}
  storage.boards = storage.boards or {}
end
script.on_init(init)
script.on_configuration_changed(init)

script.on_nth_tick(WINDOW, function(event)
  if event.tick == 0 then return end
  if not instrumented() then
    for _, player in pairs(game.players) do
      local frame = player.gui.screen["factorio-profiler"]
      if frame then frame.destroy() end
    end
    return
  end
  local rows = collect()
  for _, player in pairs(game.connected_players) do show(player, rows) end
  for _, board in pairs(storage.boards) do redraw(board, rows) end
  if addon.log then
    if not storage.counted then storage.counted, storage.counted_at = counts(), event.tick end  -- 1 回だけ
    for _, line in ipairs(lines(rows, true, nil, storage.counted)) do
      helpers.write_file("factorio-profiler.log", {"", event.tick, " ", line, "\n"}, true)
    end
  end
end)

commands.add_command("profiler", "Factorio Profiler: /profiler で表示の切り替え、/profiler detail で内訳の切り替え、/profiler count で数を数える", function(e)
  if not instrumented() then
    game.get_player(e.player_index).print("Factorio Profiler: 起動引数 --instrument-mod factorio-profiler が必要です")
    return
  end
  local view = storage.view[e.player_index] or {open = true, detail = false}
  if e.parameter == "detail" then
    view.detail = not view.detail
  elseif e.parameter == "count" then
    storage.counted, storage.counted_at, view.open = counts(), e.tick, true
  else
    view.open = not view.open
  end
  storage.view[e.player_index] = view
end)

-- 画像や GIF に数値を載せる時に、画面内の文字として描く。
remote.add_interface("factorio-profiler", {
  draw = function(args)
    local only
    if args.mods then
      only = {}
      for _, name in ipairs(args.mods) do only[name] = true end
    end
    storage.boards[#storage.boards + 1] = {surface = args.surface or 1, position = args.position or {0, 0},
      scale = args.scale or 2, detail = args.detail, only = only, objects = {}}
  end,
})
