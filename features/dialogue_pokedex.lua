return function(mod)
  local ENTRIES_PATH = "data/generated/gba/pokemon/pokedex/entries.lua"
  local translatedEntries = {}
  local catalogs = {}
  local categories

  local function gameVersion()
    local GameVersion = require("src.core.GameVersion")
    return GameVersion.get() or "firered"
  end

  local function loadCatalog(path)
    local body = assert(mod:read(path), "Catalogo ausente: " .. path)
    local chunk, err = loadstring(body, "@" .. path)
    assert(chunk, tostring(err))
    local entries = chunk()
    assert(type(entries) == "table", path .. " nao retornou uma tabela")
    for dex, text in pairs(entries) do
      assert(type(dex) == "number" and dex >= 0 and dex % 1 == 0,
        path .. " contem um numero de Pokedex invalido")
      assert(type(text) == "string", path .. " contem um texto invalido")
    end
    return entries
  end

  local function catalog(version)
    if catalogs[version] then return catalogs[version] end
    if version ~= "firered" and version ~= "leafgreen" then
      error("Versao sem catalogo da Pokedex: " .. tostring(version))
    end

    local path = "lang/pokedex_" .. version .. ".lua"
    catalogs[version] = loadCatalog(path)
    return catalogs[version]
  end

  local function categoryCatalog()
    if not categories then categories = loadCatalog("lang/pokedex_categories.lua") end
    return categories
  end

  local function encode(value)
    local kind = type(value)
    if kind == "string" then return string.format("%q", value) end
    if kind == "number" or kind == "boolean" then return tostring(value) end
    assert(kind == "table", "Tipo invalido nos dados da Pokedex: " .. kind)

    local keys = {}
    for key in pairs(value) do keys[#keys + 1] = key end
    table.sort(keys, function(a, b)
      local ta, tb = type(a), type(b)
      if ta ~= tb then return ta < tb end
      return tostring(a) < tostring(b)
    end)

    local parts = { "{" }
    for _, key in ipairs(keys) do
      assert(type(key) == "string" or type(key) == "number",
        "Chave invalida nos dados da Pokedex")
      parts[#parts + 1] = "[" .. encode(key) .. "]=" .. encode(value[key]) .. ","
    end
    parts[#parts + 1] = "}"
    return table.concat(parts)
  end

  local PokedexData = require("src.core.game3.pokedex_data")
  if not PokedexData._ptBrCategoryName then
    local getEntry = PokedexData.getEntry
    PokedexData.getEntry = function(speciesId)
      local entry = getEntry(speciesId)
      local RomText = require("src.core.game3.rom_text")
      local pokemonLabel = RomText.plain("gText_PokedexPokemon")
      pokemonLabel = pokemonLabel:gsub("^%s+", ""):gsub("%s+$", "")
      entry.categoryName = pokemonLabel .. " " .. entry.category
      return entry
    end
    PokedexData._ptBrCategoryName = true
  end

  mod.hooks:wrap("editor.gen3.cache", function(proceed, path)
    local GameVersion = require("src.core.GameVersion")
    local key = path:gsub("^" .. GameVersion.cachePrefix(), "")
    if not key:match("^data/generated/gba/") then
      key = "data/generated/gba/" .. key
    end
    if key ~= ENTRIES_PATH then return proceed(path) end

    local version = gameVersion()
    if translatedEntries[version] then return translatedEntries[version] end
    local bytes = proceed(path)
    if type(bytes) ~= "string" then return bytes end

    local chunk, err = loadstring(bytes, "@" .. ENTRIES_PATH)
    assert(chunk, tostring(err))
    local entries = chunk()
    assert(type(entries) == "table", ENTRIES_PATH .. " nao retornou uma tabela")

    local Pokemon = require("src.core.game3.pokemon")
    for nationalDex, description in pairs(catalog(version)) do
      local species = nationalDex == 0 and 0 or Pokemon.speciesFromNational(nationalDex)
      assert(species, "Especie ausente para o numero da Pokedex " .. nationalDex)
      local entry = assert(entries[species],
        "Entrada ausente para o numero da Pokedex " .. nationalDex)
      entry.description = description
      entry.description2 = description
    end
    for nationalDex, category in pairs(categoryCatalog()) do
      local species = nationalDex == 0 and 0 or Pokemon.speciesFromNational(nationalDex)
      assert(species, "Especie ausente para o numero da Pokedex " .. nationalDex)
      local entry = assert(entries[species],
        "Entrada ausente para o numero da Pokedex " .. nationalDex)
      entry.category = category
    end

    translatedEntries[version] = "return " .. encode(entries)
    return translatedEntries[version]
  end)

  mod.events:on("game.ready", function()
    local PokedexData = package.loaded["src.core.game3.pokedex_data"]
    if PokedexData then PokedexData._entries = nil end
  end)
end
