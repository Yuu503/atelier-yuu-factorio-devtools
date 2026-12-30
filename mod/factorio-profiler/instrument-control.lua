-- --instrument-mod で起動すると、全ての MOD の Lua 状態で control.lua より先に読まれる。
-- イベントの処理を計時の入れ物で包み、factorio-profiler/<MOD 名> の窓口から渡す。
-- 時間の値は Lua から読めないので、LuaProfiler のまま渡して表示やログに使う。
local real = script
local timers, calls, depth = {}, {}, {}

local function wrap(key, handler)
  if not handler then return handler end
  return function(...)
    local d = depth[key] or 0
    local timer = timers[key]
    if not timer then timer = helpers.create_profiler(true); timers[key] = timer end
    if d == 0 then timer.restart() end
    depth[key] = d + 1
    handler(...)
    depth[key] = d
    if d == 0 then timer.stop() end
    calls[key] = (calls[key] or 0) + 1
  end
end

local names
local function event_name(id)
  if type(id) == "string" then return id end
  if not names then
    names = {}
    for name, value in pairs(defines.events) do names[value] = name end
  end
  return names[id] or ("event " .. tostring(id))
end

local proxy = {}
function proxy.on_event(event, handler, ...)
  if type(event) == "table" and not event.object_name then
    for _, id in pairs(event) do real.on_event(id, wrap(event_name(id), handler), ...) end
    return
  end
  local key = type(event) == "table" and event.name or event
  return real.on_event(event, wrap(event_name(key), handler), ...)
end
function proxy.on_nth_tick(tick, handler)
  if type(tick) == "table" then
    for _, n in pairs(tick) do real.on_nth_tick(n, wrap("on_nth_tick " .. n, handler)) end
    return
  end
  return real.on_nth_tick(tick, tick and wrap("on_nth_tick " .. tick, handler))
end
script = setmetatable(proxy, {
  __index = function(_, k) return real[k] end,
  __newindex = function(_, k, v) real[k] = v end,
})

remote.add_interface("factorio-profiler/" .. real.mod_name, {
  -- 前に呼ばれてからの分を、1 tick あたりの平均にして返す。
  take = function(ticks)
    local total = helpers.create_profiler(true)
    local handlers = {}
    for key, timer in pairs(timers) do
      if (depth[key] or 0) == 0 then
        total.add(timer)
        timer.divide(ticks)
        handlers[#handlers + 1] = {name = key, timer = timer, calls = calls[key] or 0}
        timers[key], calls[key] = nil, nil
      end
    end
    total.divide(ticks)
    table.sort(handlers, function(a, b) return a.name < b.name end)
    return {total = total, handlers = handlers}
  end,
})
