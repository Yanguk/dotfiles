hs.loadSpoon("EmmyLua")

local ENGLISH = "org.sil.ukelele.keyboardlayout.canary.canary"
local KEY_ESC = hs.keycodes.map.escape
local KEY_LBRACKET = 33 -- 물리 '[' 키 (커스텀 레이아웃이라 keycode로 고정)

local function switchToEnglish()
  if hs.keycodes.currentSourceID() ~= ENGLISH then
    hs.keycodes.currentSourceID(ENGLISH)
  end
end

-- 전역에 둬야 GC로 tap이 정지되지 않음
EscTap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, function(e)
  local code = e:getKeyCode()

  -- ESC: 입력기만 영어로 바꾸고 원래 이벤트는 그대로 통과
  if code == KEY_ESC then
    switchToEnglish()
    return false
  end

  -- Ctrl+[: 영어 전환 후 ESC로 치환
  if code == KEY_LBRACKET and e:getFlags():containExactly({ "ctrl" }) then
    switchToEnglish()
    return true, {
      hs.eventtap.event.newKeyEvent({}, "escape", true),
      hs.eventtap.event.newKeyEvent({}, "escape", false),
    }
  end

  return false
end):start()

-- Control + Space -> 한/영 전환
hs.hotkey.bind({ "control" }, "space", function()
  hs.eventtap.keyStroke({ "fn" }, "F19", 0)
end)
