--------------------------------------------------------------------------------
-- Translations: the English text is the key; a missing translation shows it.
--------------------------------------------------------------------------------

local _, ns = ...

local L = setmetatable({}, { __index = function(_, key) return key end })
ns.L = L

if GetLocale() ~= "ptBR" then return end

-- the collection
L["XP and gold of the quests ready to turn in, above the quest log."] = "XP e ouro das quests prontas para entregar, acima do registro de missões."
L["Keeps the tracking you choose (Find Herbs, Find Minerals...) on."] = "Mantém ligado o rastreamento que você escolher (Encontrar Ervas, Encontrar Minerais...)."
L["Every demon's spells and ranks, without summoning them."] = "Os feitiços e ranks de todos os demônios, sem precisar invocá-los."
L["Reminds you of the buffs you're missing: Well Fed, camp, class buffs..."] = "Lembra os buffs que estão faltando: Bem Alimentado, acampamento, buffs de classe..."
L["A spellbook button that puts the highest rank of each spell on your bars."] = "Um botão no grimório que coloca o rank mais alto de cada feitiço nas barras."
L["%s isn't loaded: /zul shows the collection."] = "%s não está carregado: /zul mostra a coleção."
L["%s isn't installed: /zul shows the collection."] = "%s não está instalado: /zul mostra a coleção."
L["%s doesn't answer to %s any more."] = "%s não responde mais a %s."
L["The options can't be opened in combat."] = "As opções não podem ser abertas em combate."

-- the window
L["The collection:"] = "A coleção:"
L["Not installed"] = "Não instalado"
L["On"] = "Ligado"
L["Off"] = "Desligado"
L["Turns off on the next /reload"] = "Desliga no próximo /reload"
L["Turns on on the next /reload"] = "Liga no próximo /reload"
L["Not loaded: %s"] = "Não carregado: %s"
L["Open"] = "Abrir"
L["Options"] = "Opções"
L["Options..."] = "Opções..."
L["On for this character"] = "Ligado neste personagem"
L["Takes effect on the next /reload."] = "Vale a partir do próximo /reload."
L["The game didn't let %s be turned on or off."] = "O jogo não deixou ligar ou desligar %s."
L["Command: %s"] = "Comando: %s"
L["Install it with the CurseForge app"] = "Instale pelo app do CurseForge"
L["Not installed: in the CurseForge app, it comes with Zul's Toolkit (or search for its name)."] = "Não instalado: no app do CurseForge, ele vem com o Zul's Toolkit (ou procure pelo nome)."
L["Reload"] = "Recarregar"
L["Changes take effect on the next /reload."] = "As mudanças valem a partir do próximo /reload."

-- options and minimap
L["The collection"] = "A coleção"
L["The window with every addon of the collection: installed or not, on or off, and their windows and options."] = "A janela com todos os addons da coleção: instalados ou não, ligados ou não, e as janelas e opções de cada um."
L["Minimap"] = "Minimapa"
L["Show minimap button"] = "Mostrar botão no minimapa"
L["Left-click opens the collection, right-click a menu with each addon's window and options."] = "Clique esquerdo abre a coleção; clique direito, um menu com a janela e as opções de cada addon."
L["Group the collection's minimap buttons"] = "Agrupar os botões dos addons da coleção"
L["Hides the minimap buttons of the collection's addons (ForeverSurvivalBuffs has one): the toolkit's button opens them all. Their own settings don't change: untick this and their buttons come back."] = "Esconde os botões de minimapa dos addons da coleção (o ForeverSurvivalBuffs tem um): o botão do Toolkit abre todos. As opções de cada addon não mudam: desmarque isto e os botões voltam."
L["Each addon's window"] = "Janela de cada addon"
L["This game version has no options panel for addons."] = "Esta versão do jogo não tem painel de opções para addons."
L["Left-click: the collection"] = "Clique esquerdo: a coleção"
L["Right-click: each addon's window and options"] = "Clique direito: janela e opções de cada addon"
L["Hide minimap button"] = "Esconder botão do minimapa"
L["Minimap button hidden. /zul minimap brings it back."] = "Botão do minimapa escondido. /zul minimap traz de volta."

-- /zul
L["the collection:"] = "a coleção:"
L["not installed"] = "não instalado"
L["on"] = "ligado"
L["off"] = "desligado"
L["off after /reload"] = "desliga no /reload"
L["on after /reload"] = "liga no /reload"
L["commands:"] = "comandos:"
L["the collection's window"] = "a janela da coleção"
L["the collection in the chat"] = "a coleção no chat"
L["the toolkit's options"] = "as opções do Toolkit"
L["show or hide the minimap button"] = "mostra ou esconde o botão do minimapa"
L["what the toolkit sees (for bug reports)"] = "o que o Toolkit vê (para relatar bugs)"
L["the same as the addon's own command"] = "o mesmo que o comando do próprio addon"
