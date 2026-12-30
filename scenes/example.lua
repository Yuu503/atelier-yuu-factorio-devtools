-- 場面の例 (本体だけで動く): 箱と組立機を並べた 1 枚の画像。
return {
  size = {640, 360}, zoom = 1.5,
  start = 60, stop = 61,  -- 1 枚だけ撮る
  ticks = 120,            -- 画面なしで確かめる時に進める tick
  build = function(surface, force, place)
    place("iron-chest", -3, 0)
    place("assembling-machine-2", 0, 0)
    place("iron-chest", 3, 0)
  end,
}
