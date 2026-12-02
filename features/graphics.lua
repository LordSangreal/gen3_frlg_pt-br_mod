return function(mod)
  local ROOT = "assets/gen3-export/"
  local CACHE = "data/generated/gba/"
  local INTRO = CACHE .. "intro/"                    -- o que o jogo pede
  local MOD_INTRO = ROOT .. "intro/"                 -- onde ficam os PNGs do mod

  -- Iguais em FireRed e LeafGreen: ficam direto em intro/
  local SHARED = {
    ["intro_copyright.png"] = true,
    ["intro_presents.png"] = true,
  }
  -- Diferem entre as versões: ficam em intro/firered/ ou intro/leafgreen/
  local VERSIONED = {
    ["copyright_press_start.png"] = true,
    ["press_start.png"] = true,
    ["title_copyright.png"] = true,
    ["title_logo.png"] = true,
    ["title_press_start.png"] = true,
    ["title_screen.png"] = true,
  }

  local GameVersion = require("src.core.GameVersion")
  local function currentVersion()
    local ok, v = pcall(GameVersion.get)
    v = ok and tostring(v):lower() or ""
    if v:find("leafgreen") then return "leafgreen" end
    if v:find("firered") then return "firered" end
  end

  -- PNGs que o jogo carrega diretamente, sem passar pelo cache .rgba.
  local directImages = {}
  for _, name in ipairs({
    "back_button",
    "page_swap_lower",
    "page_swap_others",
    "page_swap_upper",
  }) do
    directImages[CACHE .. "naming/" .. name .. ".png"] = ROOT .. "naming/" .. name .. ".png"
  end

  -- Devolve o arquivo do mod para um caminho pedido pelo jogo, ou nil.
  local function resolve(src)
    if type(src) ~= "string" then return nil end
    if directImages[src] then return directImages[src] end
    local name = src:match("^" .. INTRO:gsub("%p", "%%%0") .. "([^/]+)$")
    if not name then return nil end
    if SHARED[name] then return MOD_INTRO .. name end
    if VERSIONED[name] then
      local v = currentVersion()
      if v then return MOD_INTRO .. v .. "/" .. name end
    end
  end

  local state = {
    resolve = resolve,
    read = function(file)
      local ok, bytes = pcall(function() return mod:read(file) end)
      return ok and bytes or nil
    end,
    memo = {},
    logged = false,
  }
  love.graphics._modImageState = state  -- recarregar o mod atualiza o estado

  if not love.graphics._modImageBridge then
    love.graphics._modImageBridge = true
    local newImage = love.graphics.newImage
    love.graphics.newImage = function(src, ...)
      local s = love.graphics._modImageState
      local file = s.resolve(src)
      if file then
        if s.memo[file] == nil then
          local bytes = s.read(file)
          s.memo[file] = bytes
            and love.image.newImageData(love.filesystem.newFileData(bytes, "asset.png"))
            or false
        end
        if s.memo[file] then return newImage(s.memo[file], ...) end
      end
      return newImage(src, ...)
    end
  end

  -- Os glifos adicionados ocupam as células 0x30-0x33 nas fontes latin_normal e latin_small.
  local FrlgFont = require("src.ui.game3.frlg_font")
  FrlgFont.LATIN_GLYPHS[0x30] = "Ã"
  FrlgFont.LATIN_GLYPHS[0x31] = "Õ"
  FrlgFont.LATIN_GLYPHS[0x32] = "ã"
  FrlgFont.LATIN_GLYPHS[0x33] = "õ"
  FrlgFont.invalidate()

  -- Faz a troca de assets de gráficos (fontes e larguras dos caracteres).
  local Runtime = require("src.mods.Runtime")
  local Cache = require("src.import.CacheFs")

  -- Ligue para ver no log os caminhos de chrome/fonts que o jogo pede ao cache.
  local DEBUG_ASSETS = true
  -- Ligue para logar TODO caminho pedido ao cache (uma vez cada). Barulhento.
  local DEBUG_ALL = false

  -- Fontes: o cache guarda como .rgba (bytes crus RGBA, sem cabeçalho),
  -- então o PNG do mod é convertido na hora.
  local fonts = {
    "chrome/fonts/latin_normal_fg",
    "chrome/fonts/latin_normal_shadow",
    "chrome/fonts/latin_small_fg",
    "chrome/fonts/latin_small_shadow",
  }
  -- Larguras dos caracteres: arquivos .lua repassados exatamente como estão.
  -- Esquerda = caminho que o jogo pede ao cache; direita = arquivo dentro do mod.
  local widths = {
    ["chrome/fonts/latin_widths.lua"] = "fonts/latin_widths.lua",
    ["chrome/fonts/latin_small_widths.lua"] = "fonts/latin_small_widths.lua",
  }

  local assets = {}
  local function addRawPngs(directory, names)
    for _, name in ipairs(names) do
      local relative = directory .. "/" .. name
      assets[CACHE .. relative .. ".rgba"] = {
        file = ROOT .. relative .. ".png",
        raw = true,
      }
    end
  end

  for _, n in ipairs(fonts) do
    assets[CACHE .. n .. ".rgba"] = { file = ROOT .. n .. ".png", raw = true }
  end
  for cachePath, file in pairs(widths) do
    assets[CACHE .. cachePath] = { file = file }
  end

  -- Esses consumidores leem os PNGs exportados como buffers RGBA do cache.
  addRawPngs("pokemon/battle", { "elements", "elements_exp" })
  addRawPngs("pokemon/party", {
    "slot_main",
    "slot_main_multi",
    "slot_main_multi_selected",
    "slot_main_selected",
    "slot_wide",
    "slot_wide_multi",
    "slot_wide_multi_selected",
    "slot_wide_selected",
  })
  addRawPngs("pokemon/summary", {
    "hp_bar_green",
    "hp_bar_red",
    "hp_bar_yellow",
    "layer_egg",
    "layer_info",
    "layer_info_shiny",
    "layer_moves_info",
    "layer_moves_info_shiny",
    "layer_skills",
    "layer_skills_shiny",
    "menu_info",
    "page_info",
    "status_icons",
  })
  addRawPngs("trainer_card", {
    "back_0",
    "back_0_female",
    "back_1",
    "back_1_female",
    "back_2",
    "back_2_female",
    "back_3",
    "back_3_female",
    "back_4",
    "back_4_female",
    "bg",
    "bg_female",
    "front_0",
    "front_0_female",
    "front_1",
    "front_1_female",
    "front_2",
    "front_2_female",
    "front_3",
    "front_3_female",
    "front_4",
    "front_4_female",
  })
  addRawPngs("teachy_tv", { "end", "title" })
  addRawPngs("items/tm_case", { "hm_icon" })

  -- A tela de party tenta ler este arquivo como PNG diretamente pelo cache.
  assets[CACHE .. "pokemon/party/status_icons.png"] = {
    file = ROOT .. "pokemon/party/status_icons.png",
  }

  -- Descarta fontes/chrome já carregados para que sejam relidos pela ponte.
  local function invalidateImages()
    pcall(function() require("src.ui.game3.chrome").invalidate() end)
    pcall(function() require("src.ui.game3.frlg_font").invalidate() end)
  end

  -- Reaplica a invalidação depois de Runtime.install/reset (ativar, desativar ou recarregar mods).
  if not Runtime._contentEditorLifecycle then
    Runtime._contentEditorLifecycle = true
    for _, name in ipairs({ "install", "reset" }) do
      local original = Runtime[name]
      Runtime[name] = function(...)
        original(...)
        if Cache._contentEditorInvalidate then
          local reset = Cache._contentEditorInvalidate
          Cache._contentEditorInvalidate = nil
          reset()
        end
      end
    end
  end
  Cache._contentEditorInvalidate = invalidateImages

  -- Ponte sobre a leitura do cache (readAt nos runtimes 0.3.5x+, read nos antigos).
  if type(Cache.readAt) == "function" then
    if not Cache._contentEditorBridgeAt then
      Cache._contentEditorBridgeAt = true
      local readAt = Cache.readAt
      Cache.readAt = function(path) return Runtime.call("editor.gen3.cache", readAt, path) end
    end
  elseif not Cache._contentEditorBridge then
    Cache._contentEditorBridge = true
    local read = Cache.read
    Cache.read = function(path) return Runtime.call("editor.gen3.cache", read, path) end
  end

  local memo, seen = {}, {}
  mod.hooks:wrap("editor.gen3.cache", function(proceed, path)
    local key = path:gsub("^" .. require("src.core.GameVersion").cachePrefix(), "")
    if not key:match("^data/generated/gba/") then key = CACHE .. key end
    if DEBUG_ASSETS and not seen[key] and (DEBUG_ALL or key:match("chrome/fonts")) then
      seen[key] = true
      mod.log:info("[assets] cache pediu: %s (substituir=%s)", key, tostring(assets[key] ~= nil))
    end
    local asset = assets[key]
    if not asset then return proceed(path) end
    if not memo[key] then
      local bytes = assert(mod:read(asset.file), "Missing asset " .. asset.file)
      if asset.raw then
        bytes = love.image.newImageData(love.filesystem.newFileData(bytes, "asset.png")):getString()
      end
      memo[key] = bytes
    end
    return memo[key]
  end)

  mod.events:on("game.ready", function()
    -- Faz o jogo reler as fontes (já com os arquivos substituídos).
    invalidateImages()
  end)
end
