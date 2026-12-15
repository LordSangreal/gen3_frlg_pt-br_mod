return function(mod)
  local catalogPath = "lang/dialogue.lua"
  local body = assert(mod:read(catalogPath), "Catalogo ausente: " .. catalogPath)
  local chunk, err = loadstring(body, "@" .. catalogPath)
  assert(chunk, tostring(err))
  local commonDialogue = chunk()
  assert(type(commonDialogue) == "table", catalogPath .. " nao retornou uma tabela")

  local bikePrice = commonDialogue.gText_Bicycle_Price
  local bikeDecline = commonDialogue.gText_NoThanks
  assert(type(bikePrice) == "string" and type(bikeDecline) == "string",
    "Traducoes das opcoes da loja de bicicletas ausentes")

  local departmentStoreLabels = {
    commonDialogue.gText_5F_2,
    commonDialogue.gText_4F_2,
    commonDialogue.gText_3F_2,
    commonDialogue.gText_2F_2,
    commonDialogue.gText_1F_2,
    commonDialogue.gOtherText_Exit,
  }
  for _, label in ipairs(departmentStoreLabels) do
    assert(type(label) == "string", "Traducoes do elevador do Shopping de Celadon ausentes")
  end

  local rocketHideoutLabels = {
    commonDialogue.gText_B1F,
    commonDialogue.gText_B2F,
    commonDialogue.gText_B4F,
    commonDialogue.gOtherText_Exit,
  }
  for _, label in ipairs(rocketHideoutLabels) do
    assert(type(label) == "string", "Traducoes do elevador da Equipe Rocket ausentes")
  end

  local seviiIslandMenus = {
    [44] = { commonDialogue.gText_TwoIsland, commonDialogue.gText_ThreeIsland, commonDialogue.gOtherText_Exit },
    [45] = { commonDialogue.gText_OneIsland, commonDialogue.gText_ThreeIsland, commonDialogue.gOtherText_Exit },
    [46] = { commonDialogue.gText_OneIsland, commonDialogue.gText_TwoIsland, commonDialogue.gOtherText_Exit },
    [54] = { commonDialogue.gText_SeviiIslands, commonDialogue.gText_NavelRock, commonDialogue.gOtherText_Exit },
    [55] = { commonDialogue.gText_SeviiIslands, commonDialogue.gText_BirthIsland, commonDialogue.gOtherText_Exit },
    [56] = {
      commonDialogue.gText_SeviiIslands,
      commonDialogue.gText_NavelRock,
      commonDialogue.gText_BirthIsland,
      commonDialogue.gOtherText_Exit,
    },
    [57] = {
      commonDialogue.gText_OneIsland,
      commonDialogue.gText_TwoIsland,
      commonDialogue.gText_ThreeIsland,
      commonDialogue.gOtherText_Exit,
    },
    [58] = {
      commonDialogue.gText_Vermilion,
      commonDialogue.gText_TwoIsland,
      commonDialogue.gText_ThreeIsland,
      commonDialogue.gOtherText_Exit,
    },
    [59] = {
      commonDialogue.gText_Vermilion,
      commonDialogue.gText_OneIsland,
      commonDialogue.gText_ThreeIsland,
      commonDialogue.gOtherText_Exit,
    },
    [60] = {
      commonDialogue.gText_Vermilion,
      commonDialogue.gText_OneIsland,
      commonDialogue.gText_TwoIsland,
      commonDialogue.gOtherText_Exit,
    },
    [61] = { commonDialogue.gText_Vermilion, commonDialogue.gOtherText_Exit },
  }
  for _, labels in pairs(seviiIslandMenus) do
    for _, label in ipairs(labels) do
      assert(type(label) == "string", "Traducoes do menu das ilhas Sevii ausentes")
    end
  end

  local vendingCatalogLabels = {
    commonDialogue.gText_FreshWater_200,
    commonDialogue.gText_SodaPop_300,
    commonDialogue.gText_Lemonade_350,
  }
  for _, label in ipairs(vendingCatalogLabels) do
    assert(type(label) == "string", "Traducoes da maquina de vendas de Celadon ausentes")
  end
  local vendingExit = commonDialogue.gOtherText_Exit
  assert(type(vendingExit) == "string", "Traducao da opcao sair da maquina de vendas ausente")

  local function formatVendingMenuLabel(value)
    value = value:gsub("^{FONT_NORMAL_NARROW}", "", 1)
    local item, price = value:match("^(.-){CLEAR_TO 0x57}{FONT_SMALL}(.*)$")
    assert(item and price and price ~= "", "Formato de traducao invalido na maquina de vendas")
    local FrlgFont = require("src.ui.game3.frlg_font")
    local spaceWidth = FrlgFont.measure(" ")
    assert(spaceWidth > 0, "Largura da fonte indisponivel para a maquina de vendas")
    local spaces = math.max(1, math.ceil((0x57 - FrlgFont.measure(item)) / spaceWidth))
    return item .. string.rep(" ", spaces) .. price
  end

  local function applyBikeShopMenu(Multichoice)
    local bikeShop = assert(Multichoice.LISTS[13],
      "Lista de multiescolha da loja de bicicletas ausente")
    local labels = assert(bikeShop.labels,
      "Rotulos da multiescolha da loja de bicicletas ausentes")
    assert(#labels == 2, "Lista de multiescolha da loja de bicicletas invalida")
    labels[1] = bikePrice
    labels[2] = bikeDecline
  end

  local function applyDepartmentStoreElevatorMenu(Multichoice)
    local elevator = assert(Multichoice.LISTS[31],
      "Lista de multiescolha do elevador do Shopping de Celadon ausente")
    local labels = assert(elevator.labels,
      "Rotulos da multiescolha do elevador do Shopping de Celadon ausentes")
    assert(#labels == #departmentStoreLabels,
      "Lista de multiescolha do elevador do Shopping de Celadon invalida")
    for index, label in ipairs(departmentStoreLabels) do
      labels[index] = label
    end
  end

  local function applyRocketHideoutElevatorMenu(Multichoice)
    local elevator = assert(Multichoice.LISTS[42],
      "Lista de multiescolha do elevador da Equipe Rocket ausente")
    local labels = assert(elevator.labels,
      "Rotulos da multiescolha do elevador da Equipe Rocket ausentes")
    assert(#labels == #rocketHideoutLabels,
      "Lista de multiescolha do elevador da Equipe Rocket invalida")
    for index, label in ipairs(rocketHideoutLabels) do
      labels[index] = label
    end
  end

  local function applySeviiIslandMenus(Multichoice)
    for listId, translatedLabels in pairs(seviiIslandMenus) do
      local menu = assert(Multichoice.LISTS[listId],
        "Lista de multiescolha das ilhas Sevii ausente: " .. listId)
      local labels = assert(menu.labels,
        "Rotulos de multiescolha das ilhas Sevii ausentes: " .. listId)
      assert(#labels == #translatedLabels,
        "Lista de multiescolha das ilhas Sevii invalida: " .. listId)
      for index, label in ipairs(translatedLabels) do
        labels[index] = label
      end
    end
  end

  local function applyCeladonVendingMachineMenu(Multichoice)
    local vendingMachine = assert(Multichoice.LISTS[26],
      "Lista de multiescolha da maquina de vendas de Celadon ausente")
    local labels = assert(vendingMachine.labels,
      "Rotulos da multiescolha da maquina de vendas de Celadon ausentes")
    assert(#labels == 4, "Lista de multiescolha da maquina de vendas de Celadon invalida")
    for index, value in ipairs(vendingCatalogLabels) do
      labels[index] = formatVendingMenuLabel(value)
    end
    labels[4] = vendingExit
  end

  mod.events:on("game.ready", function()
    local Multichoice = require("src.core.game3.scripting.multichoice")
    Multichoice.tryLoadCache()
    applyBikeShopMenu(Multichoice)
    applyDepartmentStoreElevatorMenu(Multichoice)
    applyRocketHideoutElevatorMenu(Multichoice)
    applySeviiIslandMenus(Multichoice)
    applyCeladonVendingMachineMenu(Multichoice)
  end)
end
