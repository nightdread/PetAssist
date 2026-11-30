--[[
  PetAssist 1.9.2 — Classic Era + Forever (experimental)

  Secure OnClick selects a pet command and delegates the current action slot
  to a separate SecureActionButton. Never /click the active macro button.
  Slot policies are prepared out of combat; slots are selected at click time.

  Forever loads Forever/Compat.lua first (PetAssistCompat). Classic Era does not.
]]

local ADDON_NAME = ...
local VERSION = "@project-version@"
-- Unpackaged working copy (placeholder not replaced by packager)
if VERSION:find("@", 1, true) then
  VERSION = "1.9.2"
end
-- Release tags include a leading v; display strings add their own prefix.
VERSION = VERSION:gsub("^v", "")

local Compat = PetAssistCompat -- optional; set by Forever/Compat.lua before this file loads

local MODE_ALL = "all"
local MODE_HARM = "harm"
local MODE_CUSTOM = "custom"

-- Slot policies: 0 = none, 1 = petattack, 2 = SoftCC (passive+follow)
local PA_NONE = 0
local PA_ASSIST = 1
local PA_SOFTCC = 2

-- ===== Localization =====
-- This structure can be extracted to a separate file for CurseForge localization system.
-- All locales fall back to English (enUS) for missing strings.
local L = {}
local locale = GetLocale()

-- Locale table builder with fallback
local function BuildLocale(translations)
  for key, value in pairs(translations.enUS) do
    L[key] = value
  end
  
  if translations[locale] then
    for key, value in pairs(translations[locale]) do
      L[key] = value
    end
  end
end

-- Localization strings: enUS is default/fallback, all other locales override only what they define
local TRANSLATIONS = {
  enUS = {
    ADDON_READY = "v%s ready [%s]: buttons %d, keys %d, extra %d.",
    RESTORE_STANCE = "Set preferred pet stance before assisting",
    REASON_RULE = "explicit spell/macro rule",
    REASON_UNKNOWN = "unknown spell",
    REASON_SOFTCC = "SoftCC Guard",
    REASON_BLACKLIST = "custom blacklist",
    REASON_UTILITY = "utility or unsupported action",
    REASON_MODE = "assist mode",
    REASON_EMPTY = "empty action",
    REASON_MACRO_PET = "macro controls its own pet",
    REASON_MACRO_POLICY = "default macro policy",
    REASON_MACRO_COMPLEX = "complex macro: choose an explicit rule",
    STANCE_BUTTON = "Preferred stance: %s",
    MACRO_BUTTON = "Macros: %s",
    HOWL_OPTION = "Recall on Howl of Terror",
    FROST_OPTION = "Recall on Frost Trap",
    RULE_USAGE = "Usage: /pa rule attack|recall|ignore|clear SpellOrMacroName",
    RULE_SAVED = "%s: %s",
    RULE_NAME_HINT = "Spell or macro name",
    RULE_APPLY = "Apply rule",
    RULE_ACTION = "Rule: %s",
    RULE_LIST = "%s = %s",
    RECALL_CONFLICT = "Recall overrides %s on %s.",
    TEST_BAD_BUTTON = "Unknown action button: %s",
    TEST_DETAIL = "%s | slot=%s | type=%s | id=%s | name=%s | policy=%s | prepared=%s | reason=%s | pending=%s | combat=%s",
    TEST_NATIVE = "Native action slot delegate | wrapped=%s | stance=%s | macros=%s",
    SLASH_HELP = "Commands: on|off|refresh|test [ButtonName]|status|config|mode|softcc|stance|macros|howl|frost|rule|rules|block|unblock|recall|ticker|welcome",
    OPTION_USAGE = "Usage: /pa %s on|off",
    MACRO_USAGE = "Usage: /pa macros auto|attack|recall|ignore",
    STANCE_USAGE = "Usage: /pa stance on|off|passive|defensive%s",
    SECURE_SNIPPETS_UNAVAILABLE = "Secure action-bar wrapping is unavailable on this client. SoftCC on cast is disabled; Recall key still works. Report the client build if this persists.",
    UI_ASSIST = "Assist",
    ENABLED = "Enabled",
    REFRESH_AFTER_COMBAT = "refresh after combat…",
    SOFTCC_GUARD = "SoftCC Guard — recall pet on Fear/Banish (passive+follow)",
    MODE_ALL_DESC = "all — spells and items, subject to rules and SoftCC",
    MODE_CUSTOM_DESC = "custom — pet always, except /pa block",
    MODE_HARM_DESC = "harm — pet on damage/DoTs, NOT on Fear/stones/buffs",
    MODE_LABEL = "Mode:",
    MODE_ALL_HINT = "Pet goes even on Life Tap / stones. SoftCC still recalls on Fear.",
    MODE_CUSTOM_HINT = "Custom list: /pa block Name  |  /pa unblock Name",
    MODE_HARM_HINT = "Corruption, curses, SB — yes. Fear/Banish — SoftCC (passive+follow). Stones — no.",
    RECALL_LABEL = "Recall (pet recall):",
    RECALL_UNBOUND = "not bound",
    CUSTOM_BLACKLIST = "Custom blacklist: %d names (custom mode only)",
    BIND_RECALL = "Bind Recall",
    PRESS_KEY = "Press a key… (Esc cancels, mac Command = Meta)",
    CLEAR = "Clear",
    RECALL_CLEARED = "Recall bind cleared.",
    REFRESH = "Refresh",
    SLASH_HINT = "/pa softcc on|off  |  /pa block Fear  |  /pa mode harm",
    ESCAPE_OPTIONS = "Esc → Options → AddOns → PetAssist",
    SUBTITLE = "Pet attacks your target with your cast (Warlock / Hunter)",
    ADDON_DISABLED = "disabled.",
    SOFTCC_ON = "SoftCC enabled.",
    SOFTCC_OFF = "SoftCC disabled.",
    STANCE_RESTORE_ON = "Stance restore enabled.",
    STANCE_RESTORE_OFF = "Stance restore disabled.",
    MODE_CHANGED = "mode → %s",
    USAGE_MODE = "Usage: /pa mode all|harm|custom (current: %s)",
    USAGE_BLOCK = "Usage: /pa block SpellName",
    BLOCK_ADDED = "Added to blacklist. Enable custom: /pa mode custom",
    BLOCKED = "block: %s",
    USAGE_UNBLOCK = "Usage: /pa unblock SpellName",
    UNBLOCKED = "unblock: %s",
    RECALL_BIND_USAGE = "Recall bind cleared. To bind: /pa recall SHIFT-F",
    RECALL_BOUND = "Recall → %s (/petpassive + /petfollow)",
    STATUS_OUTPUT = "%s | %s | SoftCC %s | stance restore %s",
    STATUS_ENABLED = "enabled v%s",
    STATUS_DISABLED = "disabled",
    SLASH_MODE_STATUS = "Mode: %s | SoftCC: %s | Stance restore: %s",
    UNKNOWN_COMMAND = "Unknown command. /pa help",
    CANNOT_BIND_COMBAT = "cannot change bind in combat.",
    SOFTCC_TOGGLE = "SoftCC → %s",
    SOFTCC_ON_DESC = "on (Fear/Banish recall pet)",
    SOFTCC_OFF_DESC = "off",
    STANCE_TOGGLE = "Stance restore → %s",
    CLASS_NOT_SUPPORTED = "PetAssist: only for Hunter and Warlock.",
  },
  
  ruRU = {
    ADDON_READY = "v%s готов [%s]: кнопок %d, клавиш %d, сторонних %d.",
    RESTORE_STANCE = "Устанавливать выбранную стойку перед атакой питомца",
    REASON_RULE = "правило способности/макроса",
    REASON_UNKNOWN = "неизвестное заклинание",
    REASON_SOFTCC = "SoftCC Guard",
    REASON_BLACKLIST = "свой список исключений",
    REASON_UTILITY = "служебное или неподдерживаемое действие",
    REASON_MODE = "режим помощи",
    REASON_EMPTY = "пустая кнопка",
    REASON_MACRO_PET = "макрос сам управляет питомцем",
    REASON_MACRO_POLICY = "общее правило макросов",
    REASON_MACRO_COMPLEX = "сложный макрос: назначь отдельное правило",
    STANCE_BUTTON = "Стойка питомца: %s",
    MACRO_BUTTON = "Макросы: %s",
    HOWL_OPTION = "Отзывать при Вое ужаса",
    FROST_OPTION = "Отзывать при Ледяной ловушке",
    RULE_USAGE = "Использование: /pa rule attack|recall|ignore|clear ИмяСпособностиИлиМакроса",
    RULE_SAVED = "%s: %s",
    RULE_NAME_HINT = "Имя способности или макроса",
    RULE_APPLY = "Применить правило",
    RULE_ACTION = "Правило: %s",
    RULE_LIST = "%s = %s",
    RECALL_CONFLICT = "Отзыв перекрывает %s на клавише %s.",
    TEST_BAD_BUTTON = "Неизвестная кнопка: %s",
    TEST_DETAIL = "%s | слот=%s | тип=%s | ID=%s | имя=%s | правило=%s | подготовлено=%s | причина=%s | ожидает=%s | бой=%s",
    TEST_NATIVE = "Отдельная кнопка исходного слота | подключена=%s | стойка=%s | макросы=%s",
    SLASH_HELP = "Команды: on|off|refresh|test [ИмяКнопки]|status|config|mode|softcc|stance|macros|howl|frost|rule|rules|block|unblock|recall|ticker|welcome",
    OPTION_USAGE = "Использование: /pa %s on|off",
    MACRO_USAGE = "Использование: /pa macros auto|attack|recall|ignore",
    STANCE_USAGE = "Использование: /pa stance on|off|passive|defensive%s",
    SECURE_SNIPPETS_UNAVAILABLE = "Обёртка панелей недоступна на этом клиенте. SoftCC при касте отключён; клавиша Recall работает. Сообщите билд клиента, если это повторяется.",
    UI_ASSIST = "Помощь (Assist)",
    ENABLED = "Включён",
    REFRESH_AFTER_COMBAT = "обновление после боя…",
    SOFTCC_GUARD = "SoftCC Guard — на Fear/Banish отзывать пета (passive+follow)",
    MODE_ALL_DESC = "all — способности и предметы с учётом правил и SoftCC",
    MODE_CUSTOM_DESC = "custom — пет всегда, кроме /pa block",
    MODE_HARM_DESC = "harm — пет на урон/DoT, НЕ на Fear/камни/баффы",
    MODE_LABEL = "Режим:",
    MODE_ALL_HINT = "Пет полетит даже от Life Tap / камней. SoftCC всё равно отзовёт на Fear.",
    MODE_CUSTOM_HINT = "Свой список: /pa block Имя  |  /pa unblock Имя",
    MODE_HARM_HINT = "Corruption, курсы, SB — да. Fear/Banish — SoftCC (passive+follow). Камни — нет.",
    RECALL_LABEL = "Recall (отзыв пета):",
    RECALL_UNBOUND = "не назначен",
    CUSTOM_BLACKLIST = "Custom blacklist: %d имён (только для режима custom)",
    BIND_RECALL = "Назначить Recall",
    PRESS_KEY = "Нажмите клавишу… (Esc — отмена; mac Command = Meta)",
    CLEAR = "Сброс",
    RECALL_CLEARED = "Recall бинд сброшен.",
    SUBTITLE = "Питомец атакует цель вместе с твоим кастом (Warlock / Hunter)",
    ADDON_DISABLED = "выключен.",
    SOFTCC_ON = "SoftCC включён.",
    SOFTCC_OFF = "SoftCC выключен.",
    STANCE_RESTORE_ON = "Восстановление стойки включено.",
    STANCE_RESTORE_OFF = "Восстановление стойки выключено.",
    MODE_CHANGED = "режим → %s",
    USAGE_MODE = "Использование: /pa mode all|harm|custom (сейчас: %s)",
    USAGE_BLOCK = "Использование: /pa block ИмяСпелла",
    BLOCK_ADDED = "Добавлено в blacklist. Включи custom: /pa mode custom",
    BLOCKED = "block: %s",
    USAGE_UNBLOCK = "Использование: /pa unblock ИмяСпелла",
    UNBLOCKED = "unblock: %s",
    RECALL_BIND_USAGE = "Recall бинд сброшен. Назначить: /pa recall SHIFT-F",
    RECALL_BOUND = "Recall → %s (/petpassive + /petfollow)",
    STATUS_ENABLED = "включён v%s",
    STATUS_DISABLED = "выключен",
    SLASH_MODE_STATUS = "Режим: %s | SoftCC: %s | Восстановление стойки: %s",
    UNKNOWN_COMMAND = "Неизвестная команда. /pa help",
    CANNOT_BIND_COMBAT = "нельзя менять бинд в бою.",
    SOFTCC_ON_DESC = "on (Fear/Banish отзывают пета)",
    STANCE_TOGGLE = "Восстановление стойки → %s",
    CLASS_NOT_SUPPORTED = "PetAssist: только для Охотника и Чернокнижника.",
  },
  
  deDE = {
    ENABLED = "Aktiviert",
    REFRESH_AFTER_COMBAT = "Aktualisierung nach dem Kampf…",
    SOFTCC_GUARD = "SoftCC-Wächter — ruft Begleiter bei Furcht/Verbannung zurück (passiv+folgen)",
    MODE_ALL_DESC = "all — Zauber und Gegenstände, abhängig von Regeln und SoftCC",
    MODE_CUSTOM_DESC = "custom — Begleiter immer, außer /pa block",
    MODE_HARM_DESC = "harm — Begleiter auf Schaden/DoTs, NICHT auf Furcht/Steine/Buffs",
    MODE_LABEL = "Modus:",
    MODE_ALL_HINT = "Begleiter greift auch bei Aderlass / Steinen an. SoftCC ruft trotzdem bei Furcht zurück.",
    MODE_CUSTOM_HINT = "Eigene Liste: /pa block Name  |  /pa unblock Name",
    MODE_HARM_HINT = "Verderbnis, Flüche, Schattenblitz — ja. Furcht/Verbannung — SoftCC (passiv+folgen). Steine — nein.",
    RECALL_LABEL = "Rückruf (Begleiterrückruf):",
    RECALL_UNBOUND = "nicht belegt",
    CUSTOM_BLACKLIST = "Eigene Sperrliste: %d Namen (nur im Modus custom)",
    BIND_RECALL = "Rückruf belegen",
    PRESS_KEY = "Taste drücken…",
    CLEAR = "Löschen",
    RECALL_CLEARED = "Rückruf-Belegung gelöscht.",
    REFRESH = "Aktualisieren",
    SUBTITLE = "Begleiter greift dein Ziel mit deinem Zauber an (Hexenmeister / Jäger)",
    ADDON_DISABLED = "deaktiviert.",
    SOFTCC_ON = "SoftCC aktiviert.",
    SOFTCC_OFF = "SoftCC deaktiviert.",
    STANCE_RESTORE_ON = "Haltungswiederherstellung aktiviert.",
    STANCE_RESTORE_OFF = "Haltungswiederherstellung deaktiviert.",
    MODE_CHANGED = "Modus → %s",
    USAGE_MODE = "Verwendung: /pa mode all|harm|custom (aktuell: %s)",
    USAGE_BLOCK = "Verwendung: /pa block Zaubername",
    BLOCK_ADDED = "Zur Sperrliste hinzugefügt. Custom aktivieren: /pa mode custom",
    BLOCKED = "gesperrt: %s",
    USAGE_UNBLOCK = "Verwendung: /pa unblock Zaubername",
    UNBLOCKED = "entsperrt: %s",
    RECALL_BIND_USAGE = "Rückruf-Belegung gelöscht. Zum Belegen: /pa recall SHIFT-F",
    RECALL_BOUND = "Rückruf → %s (/petpassive + /petfollow)",
    STATUS_ENABLED = "aktiviert v%s",
    STATUS_DISABLED = "deaktiviert",
    SLASH_HELP = "Befehle: on|off|refresh|test|status|config|mode|softcc|stance|block|unblock|recall",
    SLASH_MODE_STATUS = "Modus: %s | SoftCC: %s | Haltungswiederherstellung: %s",
    UNKNOWN_COMMAND = "Unbekannter Befehl. /pa help",
    CANNOT_BIND_COMBAT = "Belegung kann im Kampf nicht geändert werden.",
    SOFTCC_ON_DESC = "an (Furcht/Verbannung ruft Begleiter zurück)",
    STANCE_TOGGLE = "Haltungswiederherstellung → %s",
    CLASS_NOT_SUPPORTED = "PetAssist: nur für Jäger und Hexenmeister.",
  },
  
  frFR = {
    ENABLED = "Activé",
    REFRESH_AFTER_COMBAT = "actualisation après le combat…",
    SOFTCC_GUARD = "Garde SoftCC — rappelle le familier sur Peur/Bannissement (passif+suivre)",
    MODE_ALL_DESC = "all — sorts et objets, selon les règles et SoftCC",
    MODE_CUSTOM_DESC = "custom — familier toujours, sauf /pa block",
    MODE_HARM_DESC = "harm — familier sur dégâts/DoTs, PAS sur Peur/pierres/buffs",
    MODE_LABEL = "Mode :",
    MODE_ALL_HINT = "Le familier attaque même sur Connexion / pierres. SoftCC rappelle quand même sur Peur.",
    MODE_CUSTOM_HINT = "Liste personnalisée : /pa block Nom  |  /pa unblock Nom",
    MODE_HARM_HINT = "Corruption, malédictions, Trait — oui. Peur/Bannissement — SoftCC (passif+suivre). Pierres — non.",
    RECALL_LABEL = "Rappel (rappel du familier) :",
    RECALL_UNBOUND = "non lié",
    CUSTOM_BLACKLIST = "Liste noire personnalisée : %d noms (mode custom uniquement)",
    BIND_RECALL = "Lier le rappel",
    PRESS_KEY = "Appuyer sur une touche…",
    CLEAR = "Effacer",
    RECALL_CLEARED = "Liaison de rappel effacée.",
    REFRESH = "Actualiser",
    SUBTITLE = "Le familier attaque votre cible avec votre sort (Démoniste / Chasseur)",
    ADDON_DISABLED = "désactivé.",
    SOFTCC_ON = "SoftCC activé.",
    SOFTCC_OFF = "SoftCC désactivé.",
    STANCE_RESTORE_ON = "Restauration de posture activée.",
    STANCE_RESTORE_OFF = "Restauration de posture désactivée.",
    MODE_CHANGED = "mode → %s",
    USAGE_MODE = "Usage : /pa mode all|harm|custom (actuel : %s)",
    USAGE_BLOCK = "Usage : /pa block NomDuSort",
    BLOCK_ADDED = "Ajouté à la liste noire. Activer custom : /pa mode custom",
    BLOCKED = "bloqué : %s",
    USAGE_UNBLOCK = "Usage : /pa unblock NomDuSort",
    UNBLOCKED = "débloqué : %s",
    RECALL_BIND_USAGE = "Liaison de rappel effacée. Pour lier : /pa recall SHIFT-F",
    RECALL_BOUND = "Rappel → %s (/petpassive + /petfollow)",
    STATUS_ENABLED = "activé v%s",
    STATUS_DISABLED = "désactivé",
    SLASH_HELP = "Commandes : on|off|refresh|test|status|config|mode|softcc|stance|block|unblock|recall",
    SLASH_MODE_STATUS = "Mode : %s | SoftCC : %s | Restauration de posture : %s",
    UNKNOWN_COMMAND = "Commande inconnue. /pa help",
    CANNOT_BIND_COMBAT = "impossible de changer la liaison en combat.",
    SOFTCC_ON_DESC = "activé (Peur/Bannissement rappelle le familier)",
    STANCE_TOGGLE = "Restauration de posture → %s",
    CLASS_NOT_SUPPORTED = "PetAssist : uniquement pour Chasseur et Démoniste.",
  },
  
  esES = {
    ENABLED = "Activado",
    REFRESH_AFTER_COMBAT = "actualización después del combate…",
    SOFTCC_GUARD = "Guardia SoftCC — recuerda la mascota en Miedo/Destierro (pasivo+seguir)",
    MODE_ALL_DESC = "all — hechizos y objetos, según reglas y SoftCC",
    MODE_CUSTOM_DESC = "custom — mascota siempre, excepto /pa block",
    MODE_HARM_DESC = "harm — mascota en daño/DoTs, NO en Miedo/piedras/buffs",
    MODE_LABEL = "Modo:",
    MODE_ALL_HINT = "La mascota va incluso con Transfusión / piedras. SoftCC aún así recuerda en Miedo.",
    MODE_CUSTOM_HINT = "Lista personalizada: /pa block Nombre  |  /pa unblock Nombre",
    MODE_HARM_HINT = "Corrupción, maldiciones, Descarga — sí. Miedo/Destierro — SoftCC (pasivo+seguir). Piedras — no.",
    RECALL_LABEL = "Recuerdo (recuerdo de mascota):",
    RECALL_UNBOUND = "sin asignar",
    CUSTOM_BLACKLIST = "Lista negra personalizada: %d nombres (solo modo custom)",
    BIND_RECALL = "Asignar recuerdo",
    PRESS_KEY = "Pulsa una tecla…",
    CLEAR = "Limpiar",
    RECALL_CLEARED = "Asignación de recuerdo limpiada.",
    REFRESH = "Actualizar",
    SUBTITLE = "La mascota ataca tu objetivo con tu lanzamiento (Brujo / Cazador)",
    ADDON_DISABLED = "desactivado.",
    SOFTCC_ON = "SoftCC activado.",
    SOFTCC_OFF = "SoftCC desactivado.",
    STANCE_RESTORE_ON = "Restauración de postura activada.",
    STANCE_RESTORE_OFF = "Restauración de postura desactivada.",
    MODE_CHANGED = "modo → %s",
    USAGE_MODE = "Uso: /pa mode all|harm|custom (actual: %s)",
    USAGE_BLOCK = "Uso: /pa block NombreDeHechizo",
    BLOCK_ADDED = "Añadido a la lista negra. Activar custom: /pa mode custom",
    BLOCKED = "bloqueado: %s",
    USAGE_UNBLOCK = "Uso: /pa unblock NombreDeHechizo",
    UNBLOCKED = "desbloqueado: %s",
    RECALL_BIND_USAGE = "Asignación de recuerdo limpiada. Para asignar: /pa recall SHIFT-F",
    RECALL_BOUND = "Recuerdo → %s (/petpassive + /petfollow)",
    STATUS_ENABLED = "activado v%s",
    STATUS_DISABLED = "desactivado",
    SLASH_HELP = "Comandos: on|off|refresh|test|status|config|mode|softcc|stance|block|unblock|recall",
    SLASH_MODE_STATUS = "Modo: %s | SoftCC: %s | Restauración de postura: %s",
    UNKNOWN_COMMAND = "Comando desconocido. /pa help",
    CANNOT_BIND_COMBAT = "no se puede cambiar asignación en combate.",
    SOFTCC_ON_DESC = "activado (Miedo/Destierro recuerda la mascota)",
    STANCE_TOGGLE = "Restauración de postura → %s",
    CLASS_NOT_SUPPORTED = "PetAssist: solo para Cazador y Brujo.",
  },
  
  esMX = {
    -- Mexican Spanish: mostly same as esES with minor regional differences
    ENABLED = "Activado",
    SUBTITLE = "La mascota ataca tu objetivo con tu lanzamiento (Brujo / Cazador)",
    CLASS_NOT_SUPPORTED = "PetAssist: solo para Cazador y Brujo.",
  },
  
  ptBR = {
    ENABLED = "Ativado",
    REFRESH_AFTER_COMBAT = "atualização após o combate…",
    SOFTCC_GUARD = "Guarda SoftCC — chama mascote em Medo/Banimento (passivo+seguir)",
    MODE_ALL_DESC = "all — feitiços e itens, sujeitos às regras e ao SoftCC",
    MODE_CUSTOM_DESC = "custom — mascote sempre, exceto /pa block",
    MODE_HARM_DESC = "harm — mascote em dano/DoTs, NÃO em Medo/pedras/buffs",
    MODE_LABEL = "Modo:",
    MODE_ALL_HINT = "Mascote vai até em Drenar Vida / pedras. SoftCC ainda assim chama em Medo.",
    MODE_CUSTOM_HINT = "Lista personalizada: /pa block Nome  |  /pa unblock Nome",
    MODE_HARM_HINT = "Corrupção, maldições, Seta — sim. Medo/Banimento — SoftCC (passivo+seguir). Pedras — não.",
    RECALL_LABEL = "Chamar (chamar mascote):",
    RECALL_UNBOUND = "não atribuído",
    CUSTOM_BLACKLIST = "Lista negra personalizada: %d nomes (apenas modo custom)",
    BIND_RECALL = "Atribuir chamada",
    PRESS_KEY = "Pressione uma tecla…",
    CLEAR = "Limpar",
    RECALL_CLEARED = "Atribuição de chamada limpa.",
    REFRESH = "Atualizar",
    SUBTITLE = "A mascote ataca seu alvo com seu lançamento (Bruxo / Caçador)",
    ADDON_DISABLED = "desativado.",
    SOFTCC_ON = "SoftCC ativado.",
    SOFTCC_OFF = "SoftCC desativado.",
    STANCE_RESTORE_ON = "Restauração de postura ativada.",
    STANCE_RESTORE_OFF = "Restauração de postura desativada.",
    MODE_CHANGED = "modo → %s",
    USAGE_MODE = "Uso: /pa mode all|harm|custom (atual: %s)",
    USAGE_BLOCK = "Uso: /pa block NomeDaHabilidade",
    BLOCK_ADDED = "Adicionado à lista negra. Ativar custom: /pa mode custom",
    BLOCKED = "bloqueado: %s",
    USAGE_UNBLOCK = "Uso: /pa unblock NomeDaHabilidade",
    UNBLOCKED = "desbloqueado: %s",
    RECALL_BIND_USAGE = "Atribuição de chamada limpa. Para atribuir: /pa recall SHIFT-F",
    RECALL_BOUND = "Chamar → %s (/petpassive + /petfollow)",
    STATUS_ENABLED = "ativado v%s",
    STATUS_DISABLED = "desativado",
    SLASH_HELP = "Comandos: on|off|refresh|test|status|config|mode|softcc|stance|block|unblock|recall",
    SLASH_MODE_STATUS = "Modo: %s | SoftCC: %s | Restauração de postura: %s",
    UNKNOWN_COMMAND = "Comando desconhecido. /pa help",
    CANNOT_BIND_COMBAT = "não pode mudar atribuição em combate.",
    SOFTCC_ON_DESC = "ativado (Medo/Banimento chama a mascote)",
    STANCE_TOGGLE = "Restauração de postura → %s",
    CLASS_NOT_SUPPORTED = "PetAssist: apenas para Caçador e Bruxo.",
  },
  
  itIT = {
    ENABLED = "Attivato",
    REFRESH_AFTER_COMBAT = "aggiornamento dopo il combattimento…",
    SOFTCC_GUARD = "Guardia SoftCC — richiama mascotte su Paura/Esilio (passivo+segui)",
    MODE_ALL_DESC = "all — incantesimi e oggetti, secondo regole e SoftCC",
    MODE_CUSTOM_DESC = "custom — mascotte sempre, eccetto /pa block",
    MODE_HARM_DESC = "harm — mascotte su danno/DoTs, NON su Paura/pietre/buff",
    MODE_LABEL = "Modalità:",
    MODE_ALL_HINT = "La mascotte va anche su Salasso / pietre. SoftCC richiama comunque su Paura.",
    MODE_CUSTOM_HINT = "Lista personalizzata: /pa block Nome  |  /pa unblock Nome",
    MODE_HARM_HINT = "Corruzione, maledizioni, Freccia — sì. Paura/Esilio — SoftCC (passivo+segui). Pietre — no.",
    RECALL_LABEL = "Richiamo (richiamo mascotte):",
    RECALL_UNBOUND = "non assegnato",
    CUSTOM_BLACKLIST = "Lista nera personalizzata: %d nomi (solo modalità custom)",
    BIND_RECALL = "Assegna richiamo",
    PRESS_KEY = "Premi un tasto…",
    CLEAR = "Cancella",
    RECALL_CLEARED = "Assegnazione richiamo cancellata.",
    REFRESH = "Aggiorna",
    SUBTITLE = "La mascotte attacca il tuo bersaglio con il tuo lancio (Stregone / Cacciatore)",
    ADDON_DISABLED = "disattivato.",
    SOFTCC_ON = "SoftCC attivato.",
    SOFTCC_OFF = "SoftCC disattivato.",
    STANCE_RESTORE_ON = "Ripristino postura attivato.",
    STANCE_RESTORE_OFF = "Ripristino postura disattivato.",
    MODE_CHANGED = "modalità → %s",
    USAGE_MODE = "Uso: /pa mode all|harm|custom (attuale: %s)",
    USAGE_BLOCK = "Uso: /pa block NomeIncantesimo",
    BLOCK_ADDED = "Aggiunto alla lista nera. Attiva custom: /pa mode custom",
    BLOCKED = "bloccato: %s",
    USAGE_UNBLOCK = "Uso: /pa unblock NomeIncantesimo",
    UNBLOCKED = "sbloccato: %s",
    RECALL_BIND_USAGE = "Assegnazione richiamo cancellata. Per assegnare: /pa recall SHIFT-F",
    RECALL_BOUND = "Richiamo → %s (/petpassive + /petfollow)",
    STATUS_ENABLED = "attivato v%s",
    STATUS_DISABLED = "disattivato",
    SLASH_HELP = "Comandi: on|off|refresh|test|status|config|mode|softcc|stance|block|unblock|recall",
    SLASH_MODE_STATUS = "Modalità: %s | SoftCC: %s | Ripristino postura: %s",
    UNKNOWN_COMMAND = "Comando sconosciuto. /pa help",
    CANNOT_BIND_COMBAT = "impossibile cambiare assegnazione in combattimento.",
    SOFTCC_ON_DESC = "attivato (Paura/Esilio richiama la mascotte)",
    STANCE_TOGGLE = "Ripristino postura → %s",
    CLASS_NOT_SUPPORTED = "PetAssist: solo per Cacciatore e Stregone.",
  },
  
  -- Asian locales: marked as draft translations (game-terminology may need verification)
  koKR = {
    -- Korean (draft)
    ENABLED = "활성화",
    REFRESH_AFTER_COMBAT = "전투 후 새로고침…",
    SOFTCC_GUARD = "SoftCC 가드 — 공포/추방 시 소환수 회수 (수동+따라가기)",
    MODE_ALL_DESC = "all — 주문과 아이템, 규칙 및 SoftCC 적용",
    MODE_CUSTOM_DESC = "custom — 항상 소환수, /pa block 제외",
    MODE_HARM_DESC = "harm — 피해/DoT에만 소환수, 공포/돌/버프는 제외",
    MODE_LABEL = "모드:",
    SUBTITLE = "소환수가 시전과 함께 대상 공격 (흑마법사 / 사냥꾼)",
    ADDON_DISABLED = "비활성화됨.",
    SOFTCC_ON = "SoftCC 활성화됨.",
    SOFTCC_OFF = "SoftCC 비활성화됨.",
    STANCE_RESTORE_ON = "태세 복원 활성화됨.",
    STANCE_RESTORE_OFF = "태세 복원 비활성화됨.",
    CLASS_NOT_SUPPORTED = "PetAssist: 사냥꾼과 흑마법사 전용.",
  },
  
  zhCN = {
    -- Simplified Chinese (draft)
    ENABLED = "已启用",
    REFRESH_AFTER_COMBAT = "战斗后刷新…",
    SOFTCC_GUARD = "SoftCC 守护 — 恐惧/放逐时召回宠物 (被动+跟随)",
    MODE_ALL_DESC = "all — 法术和物品，受规则和 SoftCC 影响",
    MODE_CUSTOM_DESC = "custom — 总是发宠物, 除了 /pa block",
    MODE_HARM_DESC = "harm — 伤害/DoT 发宠物, 恐惧/石头/增益不发",
    MODE_LABEL = "模式:",
    SUBTITLE = "宠物随你的施法攻击目标 (术士 / 猎人)",
    ADDON_DISABLED = "已禁用。",
    SOFTCC_ON = "SoftCC 已启用。",
    SOFTCC_OFF = "SoftCC 已禁用。",
    STANCE_RESTORE_ON = "姿态恢复已启用。",
    STANCE_RESTORE_OFF = "姿态恢复已禁用。",
    CLASS_NOT_SUPPORTED = "PetAssist: 仅限猎人和术士。",
  },
  
  zhTW = {
    -- Traditional Chinese (draft)
    ENABLED = "已啟用",
    REFRESH_AFTER_COMBAT = "戰鬥後重新整理…",
    SOFTCC_GUARD = "SoftCC 守護 — 恐懼/放逐時召回寵物 (被動+跟隨)",
    MODE_ALL_DESC = "all — 法術和物品，受規則和 SoftCC 影響",
    MODE_CUSTOM_DESC = "custom — 總是發寵物, 除了 /pa block",
    MODE_HARM_DESC = "harm — 傷害/DoT 發寵物, 恐懼/石頭/增益不發",
    MODE_LABEL = "模式:",
    SUBTITLE = "寵物隨你的施法攻擊目標 (術士 / 獵人)",
    ADDON_DISABLED = "已停用。",
    SOFTCC_ON = "SoftCC 已啟用。",
    SOFTCC_OFF = "SoftCC 已停用。",
    STANCE_RESTORE_ON = "姿態恢復已啟用。",
    STANCE_RESTORE_OFF = "姿態恢復已停用。",
    CLASS_NOT_SUPPORTED = "PetAssist: 僅限獵人和術士。",
  },
}

-- Build the locale table with fallback
-- Settings use plain labels; command values remain stable for saved profiles.
local UI_TRANSLATIONS = {
  enUS = {
    UNWRAP_FAILED = "Could not restore %s: %s",
    UI_DEBUG = "Troubleshooting", UI_DEBUG_ENABLE = "Record diagnostic events (off by default)",
    UI_DEBUG_HINT = "Enable, reproduce the issue, then copy a report. Keeps the last 100 entries after /reload. No character names or macro text.",
    UI_TEST_HINT = "/pa test ActionButton1 shows the action policy and reason. Auto mode skips complex macros; add a rule if needed. PetAssist uses your current target (@target).",
    UI_REPORT = "Copy diagnostic report", UI_DEBUG_CLEAR = "Clear log",
    DEBUG_ON = "Debug recording enabled. Reproduce the issue, then use /pa report.",
    DEBUG_OFF = "Debug recording disabled; the existing log is kept.", DEBUG_CLEARED = "Diagnostic log cleared.",
    DEBUG_USAGE = "Usage: /pa debug on|off|clear. Copy a report: /pa report [ButtonName]",
    REPORT_TITLE = "PetAssist — diagnostic report", REPORT_COPY = "Click the text, select all (Ctrl+A / Cmd+A), copy and send it with the steps to reproduce.",
    UI_ENABLED = "Enable PetAssist", UI_SUBTITLE = "Commands are sent on input, even if the cast fails.",
    UI_GENERAL = "General", UI_ADVANCED = "Advanced", UI_RULES = "Rules", UI_DIAGNOSTICS = "Diagnostics",
    UI_OPEN_SETTINGS = "Open PetAssist",
    UI_ATTACK_WHEN = "When to attack", UI_HARM_SHORT = "Offensive abilities",
    UI_ALL_SHORT = "All supported actions", UI_CUSTOM_SHORT = "Use exceptions",
    UI_ATTACK_WHEN_HINT = "Offensive mode skips buffs and items. Manage exceptions in Rules. Pet commands are sent when you press an action, even if the cast fails.",
    UI_SOFTCC_SHORT = "Recall on crowd control", UI_KEEP_TARGET_SHORT = "Keep the pet’s target",
    UI_BIND_SHORT = "Set key…", UI_CLEAR_SHORT = "Clear",
    UI_SWITCH_ON = "On", UI_SWITCH_OFF = "Off",
    UI_RESTORE_SHORT = "Restore stance on attack", UI_STANCE_SHORT = "Preferred stance",
    UI_MACROS_SHORT = "Macros without a rule", UI_TICKER_SHORT = "Pet action messages",
    UI_RULE_ACTION = "Action", UI_RULE_REMOVE = "Remove rule",
    UI_WINDOW = "Window", UI_WINDOW_SCALE = "Window scale", UI_WINDOW_RESET = "Reset",
    UI_WINDOW_RESET_HINT = "Restore the default window position and scale.",
    UI_MODE = "When should your pet attack? Choose one.", UI_HARM = "Offensive abilities (recommended)",
    UI_HARM_HINT = "Attack with damage spells and curses; leave buffs and utility abilities alone.",
    UI_ALL = "All supported abilities and items", UI_ALL_HINT = "Also attack when using buffs, stones and other utility actions.",
    UI_CUSTOM = "All supported actions except your exclusions", UI_CUSTOM_HINT = "Manage your excluded names in the Rules tab.",
    UI_STANCE = "Pet stance — choose one", UI_RESTORE = "Set the selected stance when PetAssist assists",
    UI_TARGET_TITLE = "Pet target", UI_KEEP_TARGET = "Keep the pet on its current target (experimental)",
    UI_KEEP_TARGET_HINT = "When you attack another enemy, PetAssist keeps your pet on its living target. Use the pet attack button to switch manually. Pet stance and other commands may still change its target.",
    UI_TARGET_KEPT = "|cff40ff40On:|r Pet stays on its living target when you change targets.",
    UI_TARGET_SWITCHES = "|cffffd100Off:|r Pet follows your target when an eligible ability is used.",
    KEEP_TARGET_USAGE = "Usage: /pa keeptarget on|off", KEEP_TARGET_STATUS = "Keep pet target: %s (changes apply after combat)",
    UI_DEFENSIVE = "Defensive", UI_PASSIVE = "Passive", UI_ASSIST = "Assist", UI_AGGRESSIVE = "Aggressive",
    UI_STANCE_HINT = "Applies when you use an eligible action on your action bar, including after a recall. Changes made in combat apply after combat.",
    UI_RECALL = "Recall shortcut", UI_RECALL_HINT = "Stop attacking and return to you. Escape cancels key assignment.",
    UI_BIND = "Assign key", UI_UNBIND = "Remove key", UI_BINDING = "Current key: %s",
    UI_SAFETY = "Protect crowd control", UI_SOFTCC = "Recall on Fear, Banish and Freezing Trap",
    UI_SAFETY_HINT = "Makes the pet passive and brings it back to avoid breaking these effects.",
    UI_MACROS = "Macros without a custom rule — choose one", UI_AUTO = "Automatic (recommended)",
    UI_AUTO_HINT = "Recognize simple spell macros. Leave complex macros unchanged.",
    UI_ATTACK = "Send pet to attack", UI_RECALL_ACTION = "Recall pet", UI_IGNORE = "Leave pet unchanged",
    UI_MACRO_HINT = "Macros with their own pet commands always keep control of the pet.",
    UI_RULES_HINT = "Enter an exact name or drag in a macro from the action bar or macro window. Rules override the general mode and crowd-control protection.",
    UI_DROP_MACRO = "Drop macro here", UI_CHOOSE_MACRO = "Choose macro", UI_NO_MACROS = "No macros available",
    UI_MACRO_PICKED = "If you picked up the macro from the action bar, return it to its slot. Then choose and save a rule.",
    UI_NAME = "Spell or macro name", UI_DEFAULT = "Use default behavior (remove rule)",
    UI_SAVE = "Save rule", UI_SAVED = "Saved rules — click one to edit", UI_EMPTY = "No custom rules yet.",
    UI_EXCLUSIONS = "Excluded names (custom mode only)", UI_EXCLUSIONS_HINT = "Enter a name to add or remove it from the custom mode exclusions.",
    UI_ADD = "Exclude", UI_REMOVE = "Remove exclusion", UI_NO_EXCLUSIONS = "No excluded names.",
    UI_SAVED_NOTICE = "Saved: %s", UI_REMOVED_NOTICE = "Removed: %s", UI_ENTER_NAME = "Enter a spell or macro name first.",
    UI_AUTOSAVE = "Preferences save automatically; use Save rule for rules. Combat changes apply after combat.",
    UI_STATUS_ACTIVE = "PetAssist is enabled in settings", UI_STATUS_OFF = "PetAssist is disabled in settings",
    UI_STATUS_UNSUPPORTED = "Status: this class is not supported",
    UI_STATUS_UNAVAILABLE = "Status: action-bar assistance is unavailable or still loading",
    UI_STATUS_PENDING = "Changes are waiting for combat to end.", UI_STATUS_REFRESHING = "Action bars are being refreshed.", UI_STATUS_READY = "Settings applied.",
    UI_REFRESH_BUTTON = "Refresh action bars", UI_REFRESH_HINT = "Rebuild PetAssist action-bar bindings. During combat, this waits until combat ends.",
    UI_BUTTON_NAME = "Action button name (optional)", UI_BUTTON_HINT = "Press an action-bar button, then choose Last button. The check uses its current page. Or enter a name; blank uses ActionButton1.",
    UI_LAST_BUTTON = "Last button", UI_NO_LAST_BUTTON = "No connected action button used yet. Press one, then try again.",
    UI_TEST_BUTTON = "Check button", UI_TEST_RESULT = "%s (slot %s, %s #%s)\nSelected: %s\nPrepared: %s\nReason: %s\nButton hooked: %s\n%s",
    UI_YES = "yes", UI_NO = "no",
    UI_TEST_PENDING = "Changes are pending until combat ends.", UI_TEST_APPLIED = "Current settings have been applied.",
    UI_TEST_NO_ACTION = "PetAssist does not issue a pet command", UI_TEST_ATTACK = "Send pet to attack", UI_TEST_RECALL = "Recall pet",
    WELCOME_1 = "PetAssist is on: it sends your pet with your offensive abilities and recalls it on Fear, Banish and similar crowd control.",
    WELCOME_2 = "Assign a Recall key so you can pull the pet back anytime: open settings with /pa config, or use /pa recall SHIFT-F.",
    WELCOME_3 = "Short notes above the pet frame show when PetAssist acts; disable with /pa ticker off. All commands: /pa",
    TICKER_ATTACK = "|cffffd100PetAssist: pet sent to attack|r",
    TICKER_SOFTCC = "|cff9966ffPetAssist: pet recalled (crowd control guard)|r",
    TICKER_RECALL = "|cff9966ffPetAssist: pet recalled|r",
    TICKER_USAGE = "Usage: /pa ticker on|off", TICKER_STATUS = "Status notes: %s",
    UI_TICKER = "Show brief action notes above the pet frame",
    UI_TICKER_HINT = "Shows \"PetAssist: pet sent to attack\" and \"pet recalled\" when PetAssist acts. Display only; pet commands are unchanged.",
  },
  ruRU = {
    UNWRAP_FAILED = "Не удалось восстановить %s: %s",
    UI_DEBUG = "Диагностика", UI_DEBUG_ENABLE = "Записывать события отладки (по умолчанию выключено)",
    UI_DEBUG_HINT = "Включите запись, повторите проблему и скопируйте отчёт. Последние 100 записей сохраняются после /reload. Без имён персонажей и текста макросов.",
    UI_TEST_HINT = "/pa test ActionButton1 показывает правило и причину. В режиме auto сложные макросы пропускаются; можно назначить правило. PetAssist использует текущую цель (@target).",
    UI_REPORT = "Скопировать отчёт", UI_DEBUG_CLEAR = "Очистить журнал",
    DEBUG_ON = "Отладка включена. Повторите проблему и откройте /pa report.",
    DEBUG_OFF = "Отладка выключена; записанный журнал сохранён.", DEBUG_CLEARED = "Журнал отладки очищен.",
    DEBUG_USAGE = "Использование: /pa debug on|off|clear. Отчёт: /pa report [ИмяКнопки]",
    REPORT_TITLE = "PetAssist — отчёт об ошибке", REPORT_COPY = "Нажмите на текст, выделите всё (Ctrl+A / Cmd+A), скопируйте и отправьте вместе с шагами воспроизведения.",
    UI_ENABLED = "Включить PetAssist", UI_SUBTITLE = "Команда при нажатии, даже если способность не сработала.",
    UI_GENERAL = "Основные", UI_ADVANCED = "Дополнительно", UI_RULES = "Правила", UI_DIAGNOSTICS = "Диагностика",
    UI_OPEN_SETTINGS = "Открыть PetAssist",
    UI_ATTACK_WHEN = "Когда атаковать", UI_HARM_SHORT = "Атакующие способности",
    UI_ALL_SHORT = "Все поддерживаемые действия", UI_CUSTOM_SHORT = "С учётом исключений",
    UI_ATTACK_WHEN_HINT = "В режиме атакующих способностей питомец не реагирует на усиления и предметы. Исключения задаются в «Правилах». Команда отправляется при нажатии, даже если способность не сработала.",
    UI_SOFTCC_SHORT = "Отзывать при контроле", UI_KEEP_TARGET_SHORT = "Сохранять цель питомца",
    UI_BIND_SHORT = "Назначить…", UI_CLEAR_SHORT = "Сбросить",
    UI_SWITCH_ON = "Вкл.", UI_SWITCH_OFF = "Выкл.",
    UI_RESTORE_SHORT = "Восстанавливать стойку при атаке", UI_STANCE_SHORT = "Предпочтительная стойка",
    UI_MACROS_SHORT = "Макросы без правила", UI_TICKER_SHORT = "Сообщения о действиях питомца",
    UI_RULE_ACTION = "Действие", UI_RULE_REMOVE = "Удалить правило",
    UI_WINDOW = "Окно", UI_WINDOW_SCALE = "Масштаб окна", UI_WINDOW_RESET = "Сбросить",
    UI_WINDOW_RESET_HINT = "Вернуть исходное положение и масштаб окна.",
    UI_MODE = "Когда питомец должен атаковать? Выберите один вариант.", UI_HARM = "Атакующие способности (рекомендуется)",
    UI_HARM_HINT = "Атаковать при заклинаниях урона и проклятиях; не реагировать на усиления и служебные способности.",
    UI_ALL = "Все поддерживаемые способности и предметы", UI_ALL_HINT = "Атаковать также при усилениях, использовании камней и других служебных действиях.",
    UI_CUSTOM = "Все поддерживаемые действия, кроме исключений", UI_CUSTOM_HINT = "Список исключений можно изменить на вкладке «Правила».",
    UI_STANCE = "Стойка питомца — выберите одну", UI_RESTORE = "Устанавливать выбранную стойку при атаке через PetAssist",
    UI_TARGET_TITLE = "Цель питомца", UI_KEEP_TARGET = "Сохранять цель питомца (экспериментально)",
    UI_KEEP_TARGET_HINT = "При атаке другого противника питомец останется на своей живой цели. Для смены цели используйте кнопку атаки питомца. Стойка и другие команды всё ещё могут менять цель.",
    UI_TARGET_KEPT = "|cff40ff40Включено:|r питомец остаётся на своей живой цели.",
    UI_TARGET_SWITCHES = "|cffffd100Выключено:|r питомец переключается на вашу цель при подходящей способности.",
    KEEP_TARGET_USAGE = "Использование: /pa keeptarget on|off", KEEP_TARGET_STATUS = "Сохранение цели питомца: %s (изменения после боя)",
    UI_DEFENSIVE = "Защитная", UI_PASSIVE = "Пассивная", UI_ASSIST = "Поддержка (Assist)", UI_AGGRESSIVE = "Агрессивная",
    UI_STANCE_HINT = "Применяется при подходящем действии на панели персонажа, в том числе после отзыва. Изменения настройки в бою вступят в силу после боя.",
    UI_RECALL = "Клавиша отзыва", UI_RECALL_HINT = "Прекратить атаку и вернуться к вам. Escape отменяет назначение клавиши.",
    UI_BIND = "Назначить клавишу", UI_UNBIND = "Убрать клавишу", UI_BINDING = "Текущая клавиша: %s",
    UI_SAFETY = "Защита эффектов контроля", UI_SOFTCC = "Отзывать при Страхе, Изгнании и Замораживающей ловушке",
    UI_SAFETY_HINT = "Питомец переходит в пассивную стойку и возвращается, чтобы не сбить эти эффекты.",
    UI_MACROS = "Макросы без отдельного правила — выберите один вариант", UI_AUTO = "Автоматически (рекомендуется)",
    UI_AUTO_HINT = "Распознавать простые макросы заклинаний. Не менять поведение сложных макросов.",
    UI_ATTACK = "Отправить питомца в атаку", UI_RECALL_ACTION = "Отозвать питомца", UI_IGNORE = "Не менять поведение питомца",
    UI_MACRO_HINT = "Макросы со своими командами питомцу всегда сохраняют управление им.",
    UI_RULES_HINT = "Введите точное имя или перетащите макрос с панели действий или из окна макросов. Правило важнее общего режима и защиты контроля.",
    UI_DROP_MACRO = "Перетащите макрос", UI_CHOOSE_MACRO = "Выбрать макрос", UI_NO_MACROS = "Нет сохранённых макросов",
    UI_MACRO_PICKED = "Если вы взяли макрос с панели действий, верните его в ячейку. Затем выберите и сохраните правило.",
    UI_NAME = "Имя способности или макроса", UI_DEFAULT = "Поведение по умолчанию (удалить правило)",
    UI_SAVE = "Сохранить правило", UI_SAVED = "Сохранённые правила — нажмите для изменения", UI_EMPTY = "Отдельных правил пока нет.",
    UI_EXCLUSIONS = "Исключения (только для своего списка)", UI_EXCLUSIONS_HINT = "Введите имя, чтобы добавить или удалить исключение для этого режима.",
    UI_ADD = "Исключить", UI_REMOVE = "Убрать исключение", UI_NO_EXCLUSIONS = "Исключений пока нет.",
    UI_SAVED_NOTICE = "Сохранено: %s", UI_REMOVED_NOTICE = "Удалено: %s", UI_ENTER_NAME = "Сначала введите имя способности или макроса.",
    UI_AUTOSAVE = "Настройки сохраняются сразу; правила — кнопкой «Сохранить». Изменения в бою применятся после боя.",
    UI_STATUS_ACTIVE = "PetAssist включён в настройках", UI_STATUS_OFF = "PetAssist выключен в настройках",
    UI_STATUS_UNSUPPORTED = "Состояние: этот класс не поддерживается",
    UI_STATUS_UNAVAILABLE = "Состояние: управление панелями недоступно или ещё загружается",
    UI_STATUS_PENDING = "Изменения ожидают окончания боя.", UI_STATUS_REFRESHING = "Выполняется обновление панелей.", UI_STATUS_READY = "Настройки применены.",
    UI_REFRESH_BUTTON = "Обновить панели", UI_REFRESH_HINT = "Заново настроить панели PetAssist. В бою обновление выполнится после боя.",
    UI_BUTTON_NAME = "Имя кнопки на панели (необязательно)", UI_BUTTON_HINT = "Нажмите способность на панели, затем «Последняя кнопка». Проверяется текущая страница. Можно ввести имя вручную; пустое поле — ActionButton1.",
    UI_LAST_BUTTON = "Последняя кнопка", UI_NO_LAST_BUTTON = "Подключённая кнопка ещё не нажималась. Нажмите способность и повторите.",
    UI_TEST_BUTTON = "Проверить кнопку", UI_TEST_RESULT = "%s (ячейка %s, %s №%s)\nВыбрано: %s\nПодготовлено: %s\nПричина: %s\nКнопка подключена: %s\n%s",
    UI_YES = "да", UI_NO = "нет",
    UI_TEST_PENDING = "Изменения ожидают окончания боя.", UI_TEST_APPLIED = "Текущие настройки применены.",
    UI_TEST_NO_ACTION = "PetAssist не отправляет команду питомцу", UI_TEST_ATTACK = "Отправить питомца в атаку", UI_TEST_RECALL = "Отозвать питомца",
    WELCOME_1 = "PetAssist активен: отправляет питомца вместе с атакующими способностями и отзывает его при Страхе, Изгнании и подобном контроле.",
    WELCOME_2 = "Назначьте клавишу отзыва — так можно вернуть питомца в любой момент: настройки /pa config или /pa recall SHIFT-F.",
    WELCOME_3 = "Короткие пометки над фреймом питомца показывают, когда срабатывает PetAssist; отключить: /pa ticker off. Все команды: /pa",
    TICKER_ATTACK = "|cffffd100PetAssist: питомец отправлен в атаку|r",
    TICKER_SOFTCC = "|cff9966ffPetAssist: питомец отозван (защита контроля)|r",
    TICKER_RECALL = "|cff9966ffPetAssist: питомец отозван|r",
    TICKER_USAGE = "Использование: /pa ticker on|off", TICKER_STATUS = "Пометки действий: %s",
    UI_TICKER = "Показывать короткие пометки над фреймом питомца",
    UI_TICKER_HINT = "Показывает «PetAssist: питомец отправлен в атаку» и «питомец отозван», когда срабатывает PetAssist. Только отображение; команды питомцу не меняются.",
  },
}
for language, values in pairs(UI_TRANSLATIONS) do
  for key, value in pairs(values) do TRANSLATIONS[language][key] = value end
end

BuildLocale(TRANSLATIONS)

local defaults = {
  enabled = true,
  debug = false,         -- opt-in, bounded diagnostics; never records macro text
  mode = MODE_HARM,       -- all | harm | custom
  softCC = true,          -- on Fear/Banish/… pull pet back (passive+follow)
  restoreStance = true,   -- restore pet stance (e.g. /petdefensive) before /petattack on normal spells
  keepTarget = false,      -- avoid new attack orders while pettarget is alive
  stance = "defensive",
  macroPolicy = "auto",   -- auto (simple casts only) | attack | recall | ignore
  rules = {},             -- localized spell or macro name -> attack | recall | ignore
  softCCHowl = false,     -- include Howl of Terror in SoftCC (opt-in)
  softCCFrostTrap = false,-- include Frost Trap in SoftCC (opt-in)
  blacklist = {},         -- [lowerSpellName] = true (custom mode)
  recallKey = nil,        -- e.g. "SHIFT-F"
  statusTicker = true,    -- brief action notes above the pet frame (display only)
  welcomeShown = false,   -- onboarding message shown once per character
}

-- Classic Era: CC / utility that should not send the pet (localized via GetSpellInfo).
local BLOCK_SPELL_IDS = {
  -- Warlock CC / utility
  5782, 6213, 6215,           -- Fear
  710, 18647,                 -- Banish
  5484, 17928,                -- Howl of Terror
  6789, 17925, 17926,         -- Death Coil
  1098, 11725, 11726,         -- Enslave Demon
  126,                        -- Eye of Kilrogg
  1122,                       -- Inferno
  698,                        -- Ritual of Summoning
  18540,                      -- Ritual of Doom
  1454, 1455, 1456, 11687, 11688, 11689, -- Life Tap
  18220, 18937, 18938,        -- Dark Pact
  755, 3698, 3699, 3700, 11693, 11694, 11695, -- Health Funnel
  6229, 11739, 11740, 28610,  -- Shadow Ward
  687, 696,                   -- Demon Skin
  706, 1086, 11733, 11734, 11735, -- Demon Armor
  5500,                       -- Sense Demons
  132, 6512, 11743,           -- Detect Invisibility ranks
  5697,                       -- Unending Breath
  18708,                      -- Fel Domination
  19028,                      -- Soul Link
  18288,                      -- Amplify Curse
  6201, 6202, 5699, 11729, 11730, -- Create Healthstone
  693, 20752, 20755, 20756, 20757, -- Create Soulstone
  6366, 17951, 17952, 17953,  -- Create Firestone
  2362, 17727, 17728,         -- Create Spellstone
  -- Warlock demon summons
  688,                        -- Summon Imp
  697,                        -- Summon Voidwalker
  712,                        -- Summon Succubus
  691,                        -- Summon Felhunter
  30146,                      -- Summon Felguard (TBC, but keeping for compatibility)
  -- Hunter CC / utility
  5384,                       -- Feign Death
  1002,                       -- Eyes of the Beast
  6197,                       -- Eagle Eye
  1513, 14326, 14327,         -- Scare Beast
  1499, 14310, 14311,         -- Freezing Trap
  13809,                      -- Frost Trap
  19386, 24132, 24133,        -- Wyvern Sting
  19503,                      -- Scatter Shot
  20736,                      -- Distracting Shot
  1543,                       -- Flare
  1515,                       -- Tame Beast
  1462,                       -- Beast Lore
  883,                        -- Call Pet
  2641,                       -- Dismiss Pet
  982,                        -- Revive Pet
  6991,                       -- Feed Pet
  136, 3111, 3661, 3662, 13542, 13543, 13544, -- Mend Pet
  -- Hunter Aspects
  13163,                      -- Aspect of the Monkey
  13161,                      -- Aspect of the Beast
  13165,                      -- Aspect of the Hawk
  14318, 14319, 14320, 14321, 14322, 25296, -- Aspect of the Hawk ranks
  5118,                       -- Aspect of the Cheetah
  13159,                      -- Aspect of the Pack
  20043,                      -- Aspect of the Wild
  20190,                      -- Aspect of the Wild rank 2
  -- Hunter Tracking
  1494,                       -- Track Beasts
  19878,                      -- Track Demons
  19879,                      -- Track Dragonkin
  19880,                      -- Track Elementals
  19882,                      -- Track Giants
  19883,                      -- Track Humanoids
  19884,                      -- Track Undead
  19885,                      -- Track Hidden
  -- Hunter other utility
  19506,                      -- Trueshot Aura
  3045,                       -- Rapid Fire
  19263,                      -- Deterrence
  781,                        -- Disengage
}

-- Spells where the pet must STOP (SoftCC Guard): passive + follow with the cast.
-- Note: Howl of Terror and Frost Trap are opt-in via settings; Seduction removed (pet's own spell).
local SOFTCC_SPELL_IDS = {
  5782, 6213, 6215,           -- Fear
  710, 18647,                 -- Banish
  6789, 17925, 17926,         -- Death Coil
  1098, 11725, 11726,         -- Enslave Demon
  1513, 14326, 14327,         -- Scare Beast
  1499, 14310, 14311,         -- Freezing Trap
  19386, 24132, 24133,        -- Wyvern Sting
  19503,                      -- Scatter Shot
}

-- Opt-in SoftCC spells (controlled by settings)
local SOFTCC_HOWL_IDS = {
  5484, 17928,                -- Howl of Terror
}

local SOFTCC_FROST_TRAP_IDS = {
  13809,                      -- Frost Trap
}

local BARS = {
  { bind = "ACTIONBUTTON",          btn = "ActionButton" },
  { bind = "MULTIACTIONBAR1BUTTON", btn = "MultiBarBottomLeftButton" },
  { bind = "MULTIACTIONBAR2BUTTON", btn = "MultiBarBottomRightButton" },
  { bind = "MULTIACTIONBAR3BUTTON", btn = "MultiBarRightButton" },
  { bind = "MULTIACTIONBAR4BUTTON", btn = "MultiBarLeftButton" },
}

-- Extra action buttons (keybinds usually CLICK the button → PreClick is enough)
local EXTRA_BUTTON_FORMATS = {
  "DominosActionButton%d",
  "BT4Button%d",
}
for bar = 1, 10 do
  EXTRA_BUTTON_FORMATS[#EXTRA_BUTTON_FORMATS + 1] = "ElvUI_Bar" .. bar .. "Button%d"
end

local binder = CreateFrame("Frame", "PetAssistBinder", UIParent, "SecureHandlerBaseTemplate")
local header = CreateFrame("Frame", "PetAssistHeader", UIParent, "SecureHandlerBaseTemplate")

local PET = "/petattack [pet,@target,harm,nodead]"
local PET_KEEP_TARGET = "/petattack [@pettarget,noexists][@pettarget,dead] target"
local SOFTCC = "/petpassive\n/petfollow"

local recallBtn = CreateFrame("Button", "PetAssistRecall", UIParent, "SecureActionButtonTemplate")
recallBtn:RegisterForClicks("AnyUp", "AnyDown")
recallBtn:SetAttribute("type", "macro")
recallBtn:SetAttribute("*type*", "macro")
recallBtn:SetAttribute("macrotext", SOFTCC)
recallBtn:SetAttribute("*macrotext*", SOFTCC)
recallBtn:Hide()

local wrapped = {}
local actionDelegates = {}
local blockedNames = {}
local softCcNames = {}
local pendingRefresh = false
local optionsFrame
local settingsCategory -- Settings API category (Classic Era Options → AddOns)
local isHunterOrWarlock = false
local hasShownClassWarning = false
local firstLogin = true
local refreshDebounceTimer
local RefreshOptionsUI

-- Read the same effective action/page attributes used by native secure buttons.
-- The native OnClick decides which physical phase fires (including mouse-up).
-- All policy attributes are written out of combat; paging itself remains secure.
local ONCLICK_PET = [[
  if not control:GetAttribute("pa_enabled") then return end
  if self:GetEffectiveAttribute("type", button) ~= "action" then return end
  local wantDown = self:GetEffectiveAttribute("useOnKeyDown", button)
  if wantDown == nil then wantDown = control:GetAttribute("pa_keydown") == 1 end
  -- Blizzard's OnClick forwards /click and override-binding input as secure
  -- mouse clicks, which only execute on release even when UseKeyDown is on.
  -- TryUseActionButton handles native keybindings separately; we enter OnClick.
  if self:GetAttribute("pa_native") then wantDown = false end

  local slot
  if self:GetAttribute("pa_native") and self:GetID() > 0 then
    local page = self:GetEffectiveAttribute("actionpage", button)
      or tonumber(control:GetAttribute("state-page")) or 1
    slot = self:GetID() + (page - 1) * 12
  else
    slot = self:GetEffectiveAttribute("action", button)
  end
  if not slot then return end
  local allow = control:GetAttribute("pa_slot_" .. slot)
  local text
  if allow == 1 then text = control:GetAttribute("pa_assist_text")
  elseif allow == 2 then text = control:GetAttribute("pa_recall_text") end
  if not text then return end
  -- Do not re-enter the frame whose macro is executing. A distinct secure
  -- action button runs the current slot through UseAction, without rebuilding
  -- casts or user macro text. Missing delegates leave native execution intact.
  local delegate = control:GetFrameRef("pa_action_" .. self:GetName())
  if not delegate then return end
  delegate:SetAttribute("action", slot)
  delegate:SetAttribute("useOnKeyDown", wantDown)
  delegate:SetAttribute("*unit*", self:GetEffectiveAttribute("unit", button))
  delegate:SetAttribute("checkselfcast", self:GetEffectiveAttribute("checkselfcast", button))
  delegate:SetAttribute("checkfocuscast", self:GetEffectiveAttribute("checkfocuscast", button))
  delegate:SetAttribute("checkmouseovercast", self:GetEffectiveAttribute("checkmouseovercast", button))
  self:SetAttribute("*type-PetAssist", "macro")
  self:SetAttribute("*macro-PetAssist", "")
  self:SetAttribute("*macrotext-PetAssist", text .. "\n/click " .. delegate:GetName()
    .. " " .. button .. (wantDown and " 1" or " 0"))
  return "PetAssist", true
]]

-- Fallback for older Blizzard buttons without an inherited actionpage attribute.
RegisterStateDriver(header, "page", "[bar:6]6;[bar:5]5;[bar:4]4;[bar:3]3;[bar:2]2;1")

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff9966ffPetAssist|r: " .. msg)
end

local function DB()
  if type(PetAssistDB) ~= "table" then
    PetAssistDB = {}
  end
  for k, v in pairs(defaults) do
    if PetAssistDB[k] == nil then
      if type(v) == "table" then
        PetAssistDB[k] = {}
      else
        PetAssistDB[k] = v
      end
    end
  end
  if type(PetAssistDB.blacklist) ~= "table" then
    PetAssistDB.blacklist = {}
  end
  if PetAssistDB.mode ~= MODE_ALL and PetAssistDB.mode ~= MODE_HARM and PetAssistDB.mode ~= MODE_CUSTOM then
    PetAssistDB.mode = MODE_HARM
  end
  if PetAssistDB.schemaVersion ~= 1 then
    local blacklist = {}
    for name, value in pairs(PetAssistDB.blacklist) do
      if type(name) == "string" and value then blacklist[name:lower()] = true end
    end
    PetAssistDB.blacklist = blacklist
    PetAssistDB.schemaVersion = 1
  end
  if type(PetAssistDB.rules) ~= "table" then PetAssistDB.rules = {} end
  local stanceOk = PetAssistDB.stance == "passive" or PetAssistDB.stance == "defensive"
  if Compat and Compat.IsValidStance then
    stanceOk = Compat.IsValidStance(PetAssistDB.stance)
  end
  if not stanceOk then
    PetAssistDB.stance = "defensive"
  end
  if PetAssistDB.macroPolicy ~= "auto" and PetAssistDB.macroPolicy ~= "attack"
    and PetAssistDB.macroPolicy ~= "recall" and PetAssistDB.macroPolicy ~= "ignore" then
    PetAssistDB.macroPolicy = "auto"
  end
  PetAssistDB.debug = PetAssistDB.debug == true
  return PetAssistDB
end

local function SpellName(spellId)
  if not spellId then
    return nil
  end
  if Compat and Compat.SpellName then
    return Compat.SpellName(spellId)
  end
  if GetSpellInfo then
    return GetSpellInfo(spellId)
  end
  if C_Spell and C_Spell.GetSpellName then
    return C_Spell.GetSpellName(spellId)
  end
  return nil
end

local function StanceCommand(stance)
  if Compat and Compat.StanceCommand then
    return Compat.StanceCommand(stance)
  end
  return stance == "passive" and "/petpassive" or "/petdefensive"
end

local function SupportsAssistStance()
  return Compat and Compat.SupportsAssistStance and Compat.SupportsAssistStance()
end

local function SecureSnippetsOk()
  if not Compat or not Compat.SecureSnippetsAvailable then
    return true
  end
  return Compat.SecureSnippetsAvailable()
end

local hasShownSnippetWarning = false

local function RebuildBlockedNames()
  wipe(blockedNames)
  for _, spellId in ipairs(BLOCK_SPELL_IDS) do
    local name = SpellName(spellId)
    if name then
      blockedNames[name] = true
      blockedNames[name:lower()] = true
    end
  end
  wipe(softCcNames)
  for _, spellId in ipairs(SOFTCC_SPELL_IDS) do
    local name = SpellName(spellId)
    if name then
      softCcNames[name] = true
      softCcNames[name:lower()] = true
    end
  end
  -- Add opt-in SoftCC spells if enabled
  local db = DB()
  if db.softCCHowl then
    for _, spellId in ipairs(SOFTCC_HOWL_IDS) do
      local name = SpellName(spellId)
      if name then
        softCcNames[name] = true
        softCcNames[name:lower()] = true
      end
    end
  end
  if db.softCCFrostTrap then
    for _, spellId in ipairs(SOFTCC_FROST_TRAP_IDS) do
      local name = SpellName(spellId)
      if name then
        softCcNames[name] = true
        softCcNames[name:lower()] = true
      end
    end
  end
end

local function UseKeyDown()
  return GetCVarBool and GetCVarBool("ActionButtonUseKeyDown") or false
end

local function SyncKeyDownAttr()
  if not InCombatLockdown() then
    header:SetAttribute("pa_keydown", UseKeyDown() and 1 or 0)
  end
end

local function IsBlockedSpell(spellId, name)
  if spellId and blockedNames[SpellName(spellId) or ""] then
    return true
  end
  if name then
    if blockedNames[name] or blockedNames[name:lower()] then
      return true
    end
  end
  return false
end

local function IsSoftCCSpell(spellId, name)
  if spellId then
    local sn = SpellName(spellId)
    if sn and (softCcNames[sn] or softCcNames[sn:lower()]) then
      return true
    end
  end
  if name and (softCcNames[name] or softCcNames[name:lower()]) then
    return true
  end
  return false
end

local function IsCustomBlacklisted(name)
  if not name then
    return false
  end
  local bl = DB().blacklist
  return bl[name] or bl[name:lower()] or false
end

local RULE_ACTIONS = { attack = PA_ASSIST, recall = PA_SOFTCC, ignore = PA_NONE }

local function NamedRule(name)
  if name then
    return RULE_ACTIONS[DB().rules[name] or DB().rules[name:lower()]]
  end
end

local function ResolveSpell(id, name)
  local db = DB()
  name = name or SpellName(id)
  local rule = NamedRule(name)
  if rule ~= nil then return rule, L.REASON_RULE end
  if not name then return PA_NONE, L.REASON_UNKNOWN end
  if db.softCC and IsSoftCCSpell(id, name) then
    return PA_SOFTCC, L.REASON_SOFTCC
  end
  if db.mode == MODE_CUSTOM and IsCustomBlacklisted(name) then
    return PA_NONE, L.REASON_BLACKLIST
  end
  if db.mode == MODE_HARM and IsBlockedSpell(id, name) then
    return PA_NONE, L.REASON_UTILITY
  end
  return PA_ASSIST, L.REASON_MODE
end

-- Only classify an unconditional single /cast. Do not guess which branch of a
-- conditional/sequence macro will run. Explicit pet commands always own policy.
local function InspectMacro(body)
  local castName, casts = nil, 0
  local unsafe, ownsPet = false, false
  for line in (body .. "\n"):gmatch("([^\n]*)\n") do
    line = line:match("^%s*(.-)%s*$")
    local command, argument = line:match("^(/%S+)%s*(.-)$")
    local lower = command and command:lower()
    if lower and lower:match("^/pet") then ownsPet = true end
    if line ~= "" and not line:match("^#") then
      if lower == "/cast" and argument ~= "" and not argument:find("[%[%];]") then
        casts = casts + 1
        castName = argument:gsub("%s*%b()$", "")
      else
        unsafe = true
      end
    end
  end
  return not unsafe and casts == 1 and castName or nil, ownsPet
end

local function ResolveAction(actionType, id)
  if not actionType then return PA_NONE, L.REASON_EMPTY end
  local db = DB()
  if actionType == "spell" then return ResolveSpell(id) end
  if actionType == "macro" then
    if not id then return PA_NONE, L.REASON_UNKNOWN end
    local name, _, body = GetMacroInfo(id)
    if not body or body == "" then return PA_NONE, L.REASON_EMPTY end
    local castName, ownsPet = InspectMacro(body)
    if ownsPet then return PA_NONE, L.REASON_MACRO_PET end
    local rule = NamedRule(name)
    if rule ~= nil then return rule, L.REASON_RULE end
    if db.mode == MODE_CUSTOM and IsCustomBlacklisted(name) then
      return PA_NONE, L.REASON_BLACKLIST
    end
    local policy = RULE_ACTIONS[db.macroPolicy]
    if policy ~= nil then return policy, L.REASON_MACRO_POLICY end
    if castName then
      local name = SpellName(castName)
      if not name then return PA_NONE, L.REASON_UNKNOWN end
      return ResolveSpell(nil, name)
    end
    return PA_NONE, L.REASON_MACRO_COMPLEX
  end
  if actionType == "item" and db.mode ~= MODE_HARM then
    return PA_ASSIST, L.REASON_MODE
  end
  return PA_NONE, L.REASON_UTILITY
end

local function SlotFromButton(btn)
  if not btn then
    return nil
  end
  if btn.CalculateAction then
    local ok, slot = pcall(btn.CalculateAction, btn)
    if ok and slot then return slot end
  end
  if ActionButton_CalculateAction then
    local ok, slot = pcall(ActionButton_CalculateAction, btn)
    if ok and slot then
      return slot
    end
  end
  return btn:GetAttribute("action") or btn.action
end

-- ---------------------------------------------------------------------------
-- Status ticker (display only; mirrors PetAssist dispatch decisions)
-- ---------------------------------------------------------------------------
local statusFrame, statusTextField, statusTimer, recallStatusHooked
local function EnsureStatusTicker()
  if statusFrame ~= nil then return statusFrame ~= false end
  statusFrame = false
  local ok, frame = pcall(CreateFrame, "Frame", "PetAssistStatus", UIParent)
  if not ok or not frame then return false end
  frame:SetSize(340, 18)
  frame:SetFrameStrata("MEDIUM")
  local petFrame = _G.PetFrame
  if petFrame then
    frame:SetPoint("BOTTOM", petFrame, "TOP", 0, 4)
  else
    frame:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 150)
  end
  local okText, text = pcall(function()
    return frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  end)
  if not okText or not text then return false end
  text:SetPoint("CENTER", frame, "CENTER", 0, 0)
  frame:Hide()
  frame.text = text
  statusFrame, statusTextField = frame, text
  return true
end

-- Called from post-click observation hooks only. Pure display: it never changes
-- protected state. Silences itself when the setting, class or addon says so.
local function StatusNotify(message)
  if not message then return end
  if not DB().enabled or DB().statusTicker == false or not isHunterOrWarlock then return end
  if not EnsureStatusTicker() then return end
  statusTextField:SetText(message)
  statusFrame:Show()
  if statusTimer then
    statusTimer:Cancel()
    statusTimer = nil
  end
  if C_Timer and C_Timer.NewTimer then
    statusTimer = C_Timer.NewTimer(2.5, function()
      statusTimer = nil
      if statusFrame then statusFrame:Hide() end
    end)
  end
end

-- Diagnostics are read-only observers. No protected calls or frame attributes
-- are changed by recording or generating reports, including during combat.
local DEBUG_LIMIT = 100
local debugStore, reportFrame, lastActionButton
local observedButtons = {}
local function Diagnostics()
  if debugStore then return debugStore end
  if type(PetAssistDebugDB) ~= "table" then PetAssistDebugDB = {} end
  debugStore = PetAssistDebugDB
  local entries = {}
  if type(debugStore.entries) == "table" then
    for _, entry in ipairs(debugStore.entries) do
      if type(entry) == "string" then
        entries[#entries + 1] = entry:sub(1, 256)
        if #entries > DEBUG_LIMIT then table.remove(entries, 1) end
      end
    end
  end
  debugStore.entries = entries
  return debugStore
end
local function DebugRecord(kind, detail)
  if not DB().debug then return end
  local entries = Diagnostics().entries
  local now = GetServerTime and GetServerTime() or (GetTime and math.floor(GetTime()) or 0)
  entries[#entries + 1] = (tostring(now) .. " " .. kind .. " " .. (detail or "")):sub(1, 256)
  if #entries > DEBUG_LIMIT then table.remove(entries, 1) end
end
local function Identifier(value)
  return tostring(value or "unknown"):gsub("[^%w_.%-]", "?"):sub(1, 64)
end
local function ActionSummary(slot)
  local kind, id
  if slot then kind, id = GetActionInfo(slot) end
  -- Macro names and bodies are deliberately omitted, including rule names.
  return "slot=" .. tostring(slot) .. " type=" .. Identifier(kind) .. " id=" .. Identifier(id)
end
local function ObserveButton(btn, delegate)
  if observedButtons[btn] then return end
  observedButtons[btn] = true
  btn:HookScript("PostClick", function(self, button, down)
    -- Only remember connected bar buttons, not the secure delegate. This is
    -- session-only and does not write to protected frames or enable logging.
    if not delegate and wrapped[self] and DB().enabled then
      lastActionButton = self:GetName()
    end
    if delegate then
      -- The delegate click is the moment PetAssist actually dispatches.
      local slot = SlotFromButton(self)
      local policy = slot and header:GetAttribute("pa_slot_" .. slot)
      if policy == PA_ASSIST then
        StatusNotify(L.TICKER_ATTACK)
      elseif policy == PA_SOFTCC then
        StatusNotify(L.TICKER_SOFTCC)
      end
    end
    if not DB().debug then return end
    local slot = SlotFromButton(self)
    local policy = slot and header:GetAttribute("pa_slot_" .. slot)
    DebugRecord(delegate and "delegate-click" or "bar-click",
      Identifier(self:GetName()) .. " button=" .. Identifier(button)
      .. " down=" .. tostring(down) .. " " .. ActionSummary(slot)
      .. " policy=" .. tostring(policy) .. " enabled=" .. tostring(DB().enabled)
      .. " combat=" .. tostring(InCombatLockdown()))
  end)
end
local function SetDebugEnabled(enabled)
  if enabled then
    DB().debug = true
    DebugRecord("debug", "on version=" .. VERSION .. " locale=" .. locale)
  else
    DebugRecord("debug", "off")
    DB().debug = false
  end
  Print(enabled and L.DEBUG_ON or L.DEBUG_OFF)
end
local function ClearDebugLog()
  Diagnostics().entries = {}
  Print(L.DEBUG_CLEARED)
end
local function CountEntries(values)
  local count = 0
  for _ in pairs(values) do count = count + 1 end
  return count
end
local function BuildDebugReport(buttonName)
  local db = DB()
  local buildVersion, build, _, interface = "unknown", "unknown", nil, "unknown"
  if GetBuildInfo then buildVersion, build, _, interface = GetBuildInfo() end
  local _, class = UnitClass("player")
  local lines = {
    "PetAssist report format=1 version=" .. VERSION,
    "client=" .. Identifier(buildVersion) .. " build=" .. Identifier(build) .. " interface=" .. tostring(interface),
    "compat=" .. (Compat and "forever" or "era")
      .. " snippets=" .. tostring(SecureSnippetsOk())
      .. (Compat and Compat.secureSnippetError and (" err=" .. Identifier(Compat.secureSnippetError)) or ""),
    "locale=" .. locale .. " class=" .. Identifier(class),
    "enabled=" .. tostring(db.enabled) .. " secure-enabled=" .. tostring(header:GetAttribute("pa_enabled")),
    "debug=" .. tostring(db.debug) .. " combat=" .. tostring(InCombatLockdown()) .. " pending=" .. tostring(pendingRefresh),
    "mode=" .. db.mode .. " softCC=" .. tostring(db.softCC) .. " howl=" .. tostring(db.softCCHowl) .. " frost=" .. tostring(db.softCCFrostTrap),
    "restoreStance=" .. tostring(db.restoreStance) .. " stance=" .. db.stance .. " macros=" .. db.macroPolicy .. " keepTarget=" .. tostring(db.keepTarget == true),
    "keydown=" .. tostring(UseKeyDown()) .. " recallBound=" .. tostring(db.recallKey ~= nil),
    "rules=" .. CountEntries(db.rules) .. " exclusions=" .. CountEntries(db.blacklist) .. " wrapped=" .. CountEntries(wrapped),
    "petExists=" .. tostring(UnitExists and UnitExists("pet") or false),
    "targetHostile=" .. tostring(UnitCanAttack and UnitCanAttack("player", "target") or false),
    "No character names, chat, macro bodies, or custom rule names are recorded.",
    "Click records show dispatch attempts, not proof of a successful cast.",
    "Lua error text is not collected; attach the game's Lua error separately if available.",
  }
  local assistText = header:GetAttribute("pa_assist_text")
  if assistText and header:GetAttribute("pa_enabled") then
    lines[#lines + 1] = "preparedStanceCommand="
      .. (assistText:match("^(/%S+)[^\n]*\n") or "off")
  end
  if Compat then
    lines[#lines + 1] = "defensiveAssistAlias=" .. tostring(SLASH_PET_DEFENSIVEASSIST1)
      .. " defensiveAlias=" .. tostring(SLASH_PET_DEFENSIVE1)
  end
  lines[#lines + 1] = "[bar addons]"
  for _, name in ipairs({"Dominos", "Bartender4", "ElvUI", "BugGrabber", "BugSack"}) do
    local loaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    local metadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    lines[#lines + 1] = name .. " loaded=" .. tostring(loaded and loaded(name) or false)
      .. " version=" .. Identifier(metadata and metadata(name, "Version"))
  end
  lines[#lines + 1] = "[focused button]"
  buttonName = buttonName or "ActionButton1"
  local btn = _G[buttonName]
  if btn and type(btn.GetAttribute) == "function" and type(btn.GetName) == "function" then
    local slot = SlotFromButton(btn)
    local kind, id
    if slot then kind, id = GetActionInfo(slot) end
    local policy, reason = ResolveAction(kind, id)
    local delegate = actionDelegates[btn]
    lines[#lines + 1] = Identifier(buttonName) .. " " .. ActionSummary(slot)
    lines[#lines + 1] = "decision=" .. policy .. " prepared=" .. tostring(slot and header:GetAttribute("pa_slot_" .. slot)) .. " reason=" .. reason
    lines[#lines + 1] = "wrapped=" .. tostring(wrapped[btn] == true) .. " delegate=" .. Identifier(delegate and delegate:GetName())
    if delegate then lines[#lines + 1] = "delegate " .. ActionSummary(delegate:GetAttribute("action")) end
  else lines[#lines + 1] = "unknown button=" .. Identifier(buttonName) end
  lines[#lines + 1] = "[occupied slots]"
  for slot = 1, 120 do
    local kind, id = GetActionInfo(slot)
    if kind then
      local policy, reason = ResolveAction(kind, id)
      lines[#lines + 1] = ActionSummary(slot) .. " decision=" .. policy
        .. " prepared=" .. tostring(header:GetAttribute("pa_slot_" .. slot)) .. " reason=" .. reason
    end
  end
  lines[#lines + 1] = "[recent events: " .. #Diagnostics().entries .. "/" .. DEBUG_LIMIT .. "]"
  for _, entry in ipairs(Diagnostics().entries) do lines[#lines + 1] = entry end
  lines[#lines + 1] = "[end of report]"
  return table.concat(lines, "\n")
end
local function OpenDebugReport(buttonName)
  if not reportFrame then
    local f = CreateFrame("Frame", "PetAssistDebugReport", UIParent, "BackdropTemplate")
    f:SetSize(590, 480); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG")
    f:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border", tile=true, tileSize=32, edgeSize=32, insets={left=8,right=8,top=8,bottom=8}})
    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 20, -20); title:SetText(L.REPORT_TITLE)
    local hint = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 20, -48); hint:SetWidth(545); hint:SetJustifyH("LEFT"); hint:SetText(L.REPORT_COPY)
    local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -5, -5); close:SetScript("OnClick", function() f:Hide() end)
    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 20, -100); scroll:SetPoint("BOTTOMRIGHT", -40, 20)
    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetSize(520, 350); edit:SetMultiLine(true); edit:SetAutoFocus(false)
    edit:SetFontObject("ChatFontNormal"); edit:SetMaxLetters(0)
    edit:SetScript("OnEscapePressed", function() f:Hide() end)
    scroll:SetScrollChild(edit)
    f:SetScript("OnHide", function() edit:ClearFocus() end)
    f.edit, f.scroll = edit, scroll
    reportFrame = f
    UISpecialFrames = UISpecialFrames or {}
    table.insert(UISpecialFrames, "PetAssistDebugReport")
  end
  local report = BuildDebugReport(buttonName)
  local _, lineCount = report:gsub("\n", "")
  reportFrame.edit:SetHeight(math.max(350, (lineCount + 1) * 28))
  reportFrame.edit:SetText(report)
  reportFrame.scroll:SetVerticalScroll(0)
  reportFrame:Show()
  reportFrame.edit:SetFocus(); reportFrame.edit:HighlightText()
end

local function SyncPetCommand()
  local db = DB()
  local petCommand = db.keepTarget == true and PET_KEEP_TARGET or PET
  local text = petCommand
  if db.restoreStance then
    text = StanceCommand(db.stance) .. " [pet,@target,harm,nodead]\n" .. petCommand
  end
  header:SetAttribute("pa_assist_text", text)
  header:SetAttribute("pa_recall_text", SOFTCC)
end

local function PrepareSlotPolicies()
  -- Classic has ten pages of twelve action slots, including bonus/possess bars.
  for slot = 1, 120 do
    local actionType, id = GetActionInfo(slot)
    local action = ResolveAction(actionType, id)
    header:SetAttribute("pa_slot_" .. slot, action)
  end
end

local function WrapButton(realBtn)
  if not realBtn or wrapped[realBtn] or InCombatLockdown() then
    return
  end
  local name = realBtn:GetName()
  if not name then return end
  local delegate = actionDelegates[realBtn]
  if not delegate then
    delegate = CreateFrame("Button", "PetAssistAction_" .. name, UIParent, "SecureActionButtonTemplate")
    delegate:RegisterForClicks("AnyUp", "AnyDown")
    delegate:SetAttribute("type", "action")
    delegate:SetAttribute("*type*", "action")
    delegate:Hide()
    actionDelegates[realBtn] = delegate
    ObserveButton(delegate, true)
  end
  header:SetFrameRef("pa_action_" .. name, delegate)
  local ok, err = pcall(function()
    header:WrapScript(realBtn, "OnClick", ONCLICK_PET)
  end)
  if not ok then
    if Compat and Compat.MarkSnippetsUnavailable then
      Compat.MarkSnippetsUnavailable(err)
    end
    Print(string.format(L.UNWRAP_FAILED, name, tostring(err)))
    return
  end
  wrapped[realBtn] = true
  ObserveButton(realBtn, false)
end

local function UnwrapButtons()
  if InCombatLockdown() then
    return
  end
  for btn in pairs(wrapped) do
    local ok, err = pcall(function() header:UnwrapScript(btn, "OnClick") end)
    if not ok then Print(string.format(L.UNWRAP_FAILED, btn:GetName() or "button", tostring(err))) end
    pcall(function()
      btn:SetAttribute("pa_native", nil)
      btn:SetAttribute("pa_reentry", nil)
      btn:SetAttribute("*type-PetAssist", nil)
      btn:SetAttribute("*macro-PetAssist", nil)
      btn:SetAttribute("*macrotext-PetAssist", nil)
    end)
  end
  wipe(wrapped)
end

local function UpdateExtraButton(btn)
  if not btn or InCombatLockdown() then return end
  btn:SetAttribute("pa_native", false)
  WrapButton(btn)
end

local function ScanExtraButtons()
  if InCombatLockdown() then
    return 0
  end
  local n = 0
  for _, fmt in ipairs(EXTRA_BUTTON_FORMATS) do
    if _G[string.format(fmt, 1)] then
      for i = 1, 120 do
        local btn = _G[string.format(fmt, i)]
        if btn then
          UpdateExtraButton(btn)
          n = n + 1
        end
      end
    end
  end
  return n
end

local function ReportRecallConflict(key)
  local command = GetBindingAction(key)
  if command and command ~= "" and command ~= "CLICK PetAssistRecall:LeftButton" then
    Print(string.format(L.RECALL_CONFLICT, command, key))
  end
end

local function ApplyRecallBinding()
  if InCombatLockdown() then
    return
  end
  if not recallStatusHooked then
    recallStatusHooked = true
    recallBtn:HookScript("PostClick", function() StatusNotify(L.TICKER_RECALL) end)
  end
  local key = DB().recallKey
  if key and key ~= "" then
    SetOverrideBindingClick(binder, true, key, "PetAssistRecall", "LeftButton")
  end
end

local function Apply()
  if InCombatLockdown() then
    pendingRefresh = true
    return false
  end
  
  -- Class gate: only work for Hunter and Warlock
  if not isHunterOrWarlock then
    return true, 0, 0, 0
  end

  RebuildBlockedNames()
  ClearOverrideBindings(binder)
  local db = DB()
  SyncKeyDownAttr()

  if not db.enabled then
    header:SetAttribute("pa_enabled", false)
    UnwrapButtons()
    return true, 0, 0, 0
  end

  -- Forever beta builds have reported broken secure snippets; keep Recall usable.
  if not SecureSnippetsOk() then
    header:SetAttribute("pa_enabled", false)
    UnwrapButtons()
    ApplyRecallBinding()
    if not hasShownSnippetWarning then
      Print(L.SECURE_SNIPPETS_UNAVAILABLE)
      hasShownSnippetWarning = true
    end
    return true, 0, 0, 0
  end

  header:SetAttribute("pa_enabled", true)
  SyncPetCommand()
  PrepareSlotPolicies()
  local buttonCount, keyCount, extraCount = 0, 0, 0
  for _, bar in ipairs(BARS) do
    for i = 1, 12 do
      local realBtn = _G[bar.btn .. i]
      if realBtn then
        realBtn:SetAttribute("pa_native", true)
        WrapButton(realBtn)
        buttonCount = buttonCount + 1
        -- Bind the original button on every page, including currently empty slots.
        -- Its native secure action preserves macro bodies, spell ranks and targets.
        local key1, key2 = GetBindingKey(bar.bind .. i)
        if key1 then
          SetOverrideBindingClick(binder, true, key1, realBtn:GetName(), "LeftButton")
          keyCount = keyCount + 1
        end
        if key2 then
          SetOverrideBindingClick(binder, true, key2, realBtn:GetName(), "LeftButton")
          keyCount = keyCount + 1
        end
      end
    end
  end

  -- If WrapScript failed during the pass, disable bar wrapping; Recall still works.
  if Compat and Compat.secureSnippetError then
    UnwrapButtons()
    header:SetAttribute("pa_enabled", false)
    ApplyRecallBinding()
    if not hasShownSnippetWarning then
      Print(L.SECURE_SNIPPETS_UNAVAILABLE)
      hasShownSnippetWarning = true
    end
    return true, 0, 0, 0
  end

  extraCount = ScanExtraButtons()
  ApplyRecallBinding()

  return true, buttonCount, keyCount, extraCount
end

local function Refresh(quiet)
  DebugRecord("refresh", "combat=" .. tostring(InCombatLockdown()) .. " enabled=" .. tostring(DB().enabled))
  -- Cancel any pending debounced refresh
  if refreshDebounceTimer then
    refreshDebounceTimer:Cancel()
    refreshDebounceTimer = nil
  end
  
  if InCombatLockdown() then
    pendingRefresh = true
    if not quiet then
      Print(L.REFRESH_AFTER_COMBAT)
    end
    return
  end
  
  -- Class gate check
  if not isHunterOrWarlock then
    if not hasShownClassWarning then
      Print(L.CLASS_NOT_SUPPORTED)
      hasShownClassWarning = true
    end
    return
  end
  
  pendingRefresh = false
  local ok, proxiesN, keysN, extraN = Apply()
  if ok and DB().enabled and not quiet then
    Print(string.format(
      L.ADDON_READY,
      VERSION, DB().mode or MODE_HARM, proxiesN or 0, keysN or 0, extraN or 0
    ))
  end
end

local function DebouncedRefresh()
  if refreshDebounceTimer then
    refreshDebounceTimer:Cancel()
  end
  refreshDebounceTimer = C_Timer.NewTimer(0.1, function()
    refreshDebounceTimer = nil
    Refresh(true)
    if RefreshOptionsUI then RefreshOptionsUI() end
  end)
end

-- ---------------------------------------------------------------------------
-- Options UI (Esc → Options → AddOns → PetAssist)
-- ---------------------------------------------------------------------------

local function ShowWelcome()
  -- One-time onboarding for new players; /pa welcome repeats it on request.
  if not isHunterOrWarlock then return end
  Print(L.WELCOME_1)
  Print(L.WELCOME_2)
  Print(L.WELCOME_3)
end

local function ModeLabel(mode)
  if mode == MODE_ALL then
    return L.MODE_ALL_DESC
  elseif mode == MODE_CUSTOM then
    return L.MODE_CUSTOM_DESC
  end
  return L.MODE_HARM_DESC
end

-- Shared by the graphical inspector and the existing slash command. This only
-- reads prepared attributes; protected actions remain untouched during combat.
local function InspectButton(buttonName)
  buttonName = (buttonName or ""):match("^%s*(.-)%s*$")
  if buttonName == "" then buttonName = "ActionButton1" end
  local btn = _G[buttonName]
  if not btn or type(btn.GetAttribute) ~= "function" then
    local message = string.format(L.TEST_BAD_BUTTON, buttonName)
    return nil, nil, message
  end
  local slot = SlotFromButton(btn)
  local actionType, id
  if slot then actionType, id = GetActionInfo(slot) end
  local action, reason = ResolveAction(actionType, id)
  local prepared = slot and header:GetAttribute("pa_slot_" .. slot) or PA_NONE
  local name = actionType == "spell" and SpellName(id)
  if actionType == "macro" then name = GetMacroInfo(id) end
  local detail = string.format(L.TEST_DETAIL, buttonName, tostring(slot), tostring(actionType),
    tostring(id), tostring(name), tostring(action), tostring(prepared), reason,
    tostring(pendingRefresh), tostring(InCombatLockdown()))
  local native = string.format(L.TEST_NATIVE, tostring(wrapped[btn] == true), tostring(DB().stance), tostring(DB().macroPolicy))
  local function policyLabel(policy)
    return policy == PA_ASSIST and L.UI_TEST_ATTACK or policy == PA_SOFTCC and L.UI_TEST_RECALL or L.UI_TEST_NO_ACTION
  end
  local suffix = pendingRefresh and L.UI_TEST_PENDING
    or refreshDebounceTimer and L.UI_STATUS_REFRESHING
    or not isHunterOrWarlock and L.UI_STATUS_UNSUPPORTED
    or not DB().enabled and L.UI_STATUS_OFF
    or not header:GetAttribute("pa_enabled") and L.UI_STATUS_UNAVAILABLE
    or L.UI_TEST_APPLIED
  return detail, native, string.format(L.UI_TEST_RESULT, buttonName, tostring(slot), tostring(actionType), tostring(id),
    policyLabel(action), policyLabel(prepared), reason, wrapped[btn] and L.UI_YES or L.UI_NO, suffix)
end

RefreshOptionsUI = function()
  if not optionsFrame then return end
  -- The panel can remain registered while hidden. Rebuild its dynamic rule
  -- rows only when visible; OnShow performs a full refresh when it opens.
  if optionsFrame.IsShown and not optionsFrame:IsShown() then return end
  local f, db = optionsFrame, DB()
  if f.clearDiagnostic then f.clearDiagnostic() end
  f.enableCheck:SetChecked(db.enabled)
  if f.debugCheck then f.debugCheck:SetChecked(db.debug) end
  f.softCcCheck:SetChecked(db.softCC ~= false)
  f.restoreStanceCheck:SetChecked(db.restoreStance ~= false)
  f.keepTargetCheck:SetChecked(db.keepTarget == true)
  if f.targetSummary then
    f.targetSummary:SetText(db.keepTarget and L.UI_TARGET_KEPT or L.UI_TARGET_SWITCHES)
  end
  if f.generalStatus then
    f.generalStatus:SetText(pendingRefresh and L.UI_STATUS_PENDING or L.UI_AUTOSAVE)
  end
  f.howlCheck:SetChecked(db.softCCHowl)
  f.frostCheck:SetChecked(db.softCCFrostTrap)
  if f.tickerCheck then f.tickerCheck:SetChecked(db.statusTicker ~= false) end
  for _, group in ipairs(f.choiceGroups) do
    for value, check in pairs(group.buttons) do
      local selected = value == group.get()
      check:SetChecked(selected)
      local card = group.cards[value]
      if selected then
        card.fill:SetColorTexture(0.20, 0.25, 0.20, 0.90)
        card.accent:SetColorTexture(0.52, 0.75, 0.36, 1)
      else
        card.fill:SetColorTexture(0.10, 0.11, 0.13, 0.72)
        card.accent:SetColorTexture(0.32, 0.31, 0.27, 0.8)
      end
    end
  end
  if f.refreshRecall then f.refreshRecall() end
  for _, refresh in ipairs(f.selectors) do refresh() end
  if f.statusText then
    local status = not isHunterOrWarlock and L.UI_STATUS_UNSUPPORTED
      or db.enabled and L.UI_STATUS_ACTIVE or L.UI_STATUS_OFF
    local state = pendingRefresh and L.UI_STATUS_PENDING
      or refreshDebounceTimer and L.UI_STATUS_REFRESHING
      or not isHunterOrWarlock and ""
      or not db.enabled and ""
      or db.enabled and not header:GetAttribute("pa_enabled") and L.UI_STATUS_UNAVAILABLE
      or L.UI_STATUS_READY
    f.statusText:SetText(status .. "\n" .. state)
    if f.windowStatus then
      local notice = not isHunterOrWarlock and status or state
      f.windowStatus:SetText(notice ~= L.UI_STATUS_READY and notice or "")
    end
  end
  f.updateRuleList()
end

local function CreateOptions()
  if optionsFrame then return optionsFrame end
  local standalone = Compat and Compat.isForever
  local f = CreateFrame("Frame", "PetAssistOptionsPanel", standalone and UIParent or nil)
  f.name = "PetAssist"
  f:Hide()
  f.choiceGroups = {}
  f.selectors = {}
  local serial = 0
  local palette = {
    edge = {0.39, 0.31, 0.24, 1},
    accent = {0.86, 0.65, 0.37, 1},
    paper = {0.94, 0.90, 0.83, 1},
    muted = {0.69, 0.65, 0.63, 1},
    background = {0.055, 0.049, 0.066, 1},
    sidebar = {0.080, 0.066, 0.096, 1},
    panel = {0.102, 0.086, 0.120, 1},
    control = {0.135, 0.111, 0.156, 1},
    active = {0.23, 0.16, 0.19, 1},
    hover = {0.93, 0.71, 0.47, 0.13},
  }
  local function Fill(parent, layer, inset, color, sublevel)
    local texture = parent:CreateTexture(nil, layer, nil, sublevel)
    texture:SetPoint("TOPLEFT", inset, -inset)
    texture:SetPoint("BOTTOMRIGHT", -inset, inset)
    texture:SetColorTexture(unpack(color))
    return texture
  end
  local function Text(parent, text, y, heading)
    local label = parent:CreateFontString(nil, "ARTWORK", (heading == "title" and "GameFontNormalLarge") or (heading and "GameFontNormal" or "GameFontHighlightSmall"))
    label:SetPoint("TOPLEFT", 4, -y)
    label:SetWidth(500)
    label:SetJustifyH("LEFT")
    label:SetText(text)
    if standalone then label:SetTextColor(unpack(heading and palette.accent or palette.paper)) end
    return label
  end
  local function Button(parent, text, x, y, width, click)
    local b = CreateFrame("Button", nil, parent, not standalone and "UIPanelButtonTemplate" or nil)
    b:SetPoint("TOPLEFT", x, -y)
    b:SetSize(width, 26)
    if standalone then
      Fill(b, "BACKGROUND", 0, palette.edge)
      Fill(b, "BACKGROUND", 1, palette.control, 1)
      Fill(b, "HIGHLIGHT", 1, palette.hover)
      local caption = b:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
      caption:SetPoint("LEFT", 8, 0)
      caption:SetPoint("RIGHT", -8, 0)
      caption:SetWordWrap(false)
      caption:SetTextColor(unpack(palette.paper))
      b:SetFontString(caption)
    end
    b:SetText(text)
    b:SetScript("OnClick", click)
    return b
  end
  local function Check(parent, text, y, click)
    serial = serial + 1
    local name = "PetAssistOption" .. serial
    local check = CreateFrame("CheckButton", name, parent, "UICheckButtonTemplate")
    check:SetPoint("TOPLEFT", 0, -y)
    local label = _G[name .. "Text"]
    label:SetText(text)
    label:SetWidth(466)
    label:SetJustifyH("LEFT")
    check:SetScript("OnClick", click)
    return check
  end
  -- Use ordinary UI textures, separate from protected action buttons.
  local function Panel(parent, y, height)
    local bg = parent:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("TOPLEFT", 0, -y)
    bg:SetSize(504, height)
    bg:SetColorTexture(0.06, 0.07, 0.09, 0.72)
    local line = parent:CreateTexture(nil, "BACKGROUND", nil, 1)
    line:SetPoint("TOPLEFT", 0, -y)
    line:SetSize(504, 2)
    line:SetColorTexture(0.64, 0.49, 0.25, 0.8)
  end
  local function Changed() Refresh(true); RefreshOptionsUI() end
  local function Choices(parent, y, entries, get, set)
    local group = {buttons = {}, cards = {}, get = get}
    for _, entry in ipairs(entries) do
      local value = entry[1]
      local card = CreateFrame("Button", nil, parent)
      card:SetPoint("TOPLEFT", 0, -y)
      card:SetSize(500, entry[3] and 68 or 32)
      card.fill = card:CreateTexture(nil, "BACKGROUND")
      card.fill:SetAllPoints(card)
      card.accent = card:CreateTexture(nil, "ARTWORK")
      card.accent:SetPoint("TOPLEFT", 0, 0)
      card.accent:SetSize(3, entry[3] and 68 or 32)
      card:SetScript("OnClick", function() set(value); RefreshOptionsUI() end)
      group.cards[value] = card
      group.buttons[value] = Check(parent, entry[2], y, function()
        set(value)
        RefreshOptionsUI()
      end)
      if entry[3] then Text(card, entry[3], 32) end
      y = y + (entry[3] and 74 or 36)
    end
    f.choiceGroups[#f.choiceGroups + 1] = group
    return group
  end

  local function Hint(button, title, description)
    button:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText(title, 1, 0.82, 0.53)
      GameTooltip:AddLine(description, 0.94, 0.90, 0.83, true)
      GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
  end
  local function Row(parent, y, label, description)
    local row = CreateFrame("Frame", nil, parent)
    row:SetPoint("TOPLEFT", 0, -y)
    row:SetSize(504, 40)
    Fill(row, "BACKGROUND", 0, palette.panel)
    local rule = row:CreateTexture(nil, "BACKGROUND", nil, 1)
    rule:SetPoint("BOTTOMLEFT", 0, 0)
    rule:SetPoint("BOTTOMRIGHT", 0, 0)
    rule:SetHeight(1)
    rule:SetColorTexture(unpack(palette.edge))
    local caption = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    caption:SetPoint("LEFT", 12, 0)
    caption:SetTextColor(unpack(palette.paper))
    caption:SetText(label)
    if description then
      local help = Button(row, "?", 472, 8, 22)
      help:SetHeight(24)
      Hint(help, label, description)
    end
    return row
  end
  local function Switch(row, click)
    local check = CreateFrame("CheckButton", nil, row)
    check:SetPoint("TOPRIGHT", -44, -8)
    check:SetSize(72, 24)
    Fill(check, "BACKGROUND", 0, palette.edge)
    local track = Fill(check, "BACKGROUND", 1, palette.control, 1)
    Fill(check, "HIGHLIGHT", 1, palette.hover)
    local thumb = check:CreateTexture(nil, "ARTWORK")
    thumb:SetSize(10, 12)
    local state = check:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    state:SetPoint("CENTER", 0, 0)
    local setChecked = check.SetChecked
    function check:SetChecked(checked)
      setChecked(self, checked)
      track:SetColorTexture(unpack(checked and palette.active or palette.control))
      thumb:ClearAllPoints()
      thumb:SetPoint(checked and "RIGHT" or "LEFT", checked and -5 or 5, 0)
      thumb:SetColorTexture(unpack(checked and palette.accent or palette.muted))
      state:SetText(checked and L.UI_SWITCH_ON or L.UI_SWITCH_OFF)
      state:SetTextColor(unpack(checked and palette.accent or palette.paper))
    end
    check:SetScript("OnClick", click)
    return check
  end
  local function Selector(row, entries, get, set)
    local button = Button(row, "", 224, 7, 236)
    button:GetFontString():SetPoint("RIGHT", -26, 0)
    local arrow = button:CreateTexture(nil, "ARTWORK")
    arrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    arrow:SetSize(16, 16)
    arrow:SetPoint("RIGHT", -7, 0)
    local labels = {}
    for _, entry in ipairs(entries) do labels[entry[1]] = entry[2] end
    f.selectors[#f.selectors + 1] = function() button:SetText(labels[get()] or "") end
    button:SetScript("OnClick", function(owner)
      MenuUtil.CreateContextMenu(owner, function(_, menu)
        for _, entry in ipairs(entries) do
          local value, label = entry[1], entry[2]
          menu:CreateRadio(label, function() return get() == value end, function()
            set(value)
            RefreshOptionsUI()
          end)
        end
      end)
    end)
    return button
  end

  local applyWindow
  local windowWidth, windowHeight = 734, 510
  local compact = standalone and MenuUtil and MenuUtil.CreateContextMenu
  if standalone then
    f:SetSize(windowWidth, windowHeight)
    local function WindowSettings()
      local db = DB()
      if type(db.optionsWindow) ~= "table" then db.optionsWindow = {} end
      return db.optionsWindow
    end
    local function ValidCoordinate(value)
      return type(value) == "number" and value >= 0 and value <= 1
    end
    applyWindow = function()
      local window = WindowSettings()
      local scale = tonumber(window.scale) or 1
      if not (scale >= 0.8 and scale <= 1.2) then scale = 1 end
      local width, height = UIParent:GetWidth(), UIParent:GetHeight()
      if width > 0 and height > 0 then
        scale = math.min(scale, width / windowWidth, height / windowHeight)
      end
      f:SetScale(scale)
      f:ClearAllPoints()
      if ValidCoordinate(window.x) and ValidCoordinate(window.y) then
        f:SetPoint("CENTER", UIParent, "BOTTOMLEFT", window.x * width / scale, window.y * height / scale)
      else
        f:SetPoint("CENTER")
      end
    end
    applyWindow()
    f:RegisterEvent("DISPLAY_SIZE_CHANGED")
    f:RegisterEvent("UI_SCALE_CHANGED")
    f:SetScript("OnEvent", applyWindow)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    if UISpecialFrames then table.insert(UISpecialFrames, f:GetName()) end

    Fill(f, "BACKGROUND", 0, palette.edge)
    Fill(f, "BACKGROUND", 1, palette.background, 1)
    local sidebar = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    sidebar:SetPoint("TOPLEFT", 1, -64)
    sidebar:SetPoint("BOTTOMLEFT", 1, 1)
    sidebar:SetWidth(158)
    sidebar:SetColorTexture(unpack(palette.sidebar))
    local banner = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    banner:SetPoint("TOPLEFT", 1, -1)
    banner:SetPoint("TOPRIGHT", -1, -1)
    banner:SetHeight(62)
    banner:SetColorTexture(unpack(palette.sidebar))
    if banner.SetGradient and CreateColor then
      banner:SetGradient("HORIZONTAL", CreateColor(0.23, 0.14, 0.24, 1), CreateColor(unpack(palette.background)))
    end
    local divider = f:CreateTexture(nil, "BORDER")
    divider:SetPoint("TOPLEFT", 1, -63)
    divider:SetPoint("TOPRIGHT", -1, -63)
    divider:SetHeight(1)
    divider:SetColorTexture(unpack(palette.edge))

    local drag = CreateFrame("Frame", nil, f)
    drag:SetPoint("TOPLEFT", 1, -1)
    drag:SetPoint("TOPRIGHT", -44, -1)
    drag:SetHeight(61)
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    drag:SetScript("OnDragStart", function() f:StartMoving() end)
    drag:SetScript("OnDragStop", function()
      f:StopMovingOrSizing()
      local x, y = f:GetCenter()
      local width, height = UIParent:GetWidth(), UIParent:GetHeight()
      if x and y and width > 0 and height > 0 then
        local window, scale = WindowSettings(), f:GetScale()
        window.x, window.y = x * scale / width, y * scale / height
      end
    end)
    Button(f, "×", windowWidth - 40, 18, 26, function() f:Hide() end)
  end
  local icon = f:CreateTexture(nil, "ARTWORK")
  icon:SetPoint("TOPLEFT", 16, -14)
  icon:SetSize(34, 34)
  icon:SetTexture(standalone and "Interface\\AddOns\\PetAssist\\icon" or "Interface\\Icons\\Ability_Hunter_BeastTaming")
  local title = Text(f, standalone and "PetAssist" or "PetAssist " .. VERSION, 16, "title")
  title:ClearAllPoints(); title:SetPoint("TOPLEFT", 58, standalone and -22 or -16)
  local function SetEnabled(self)
    DB().enabled = self:GetChecked() and true or false
    Changed()
  end
  if not compact then
    local sub = Text(f, L.UI_SUBTITLE, 42)
    sub:ClearAllPoints(); sub:SetPoint("TOPLEFT", 58, -42); sub:SetWidth(458)
    f.enableCheck = Check(f, L.UI_ENABLED, 66, SetEnabled)
    f.enableCheck:ClearAllPoints(); f.enableCheck:SetPoint("TOPLEFT", standalone and 168 or 12, -66)
  end

  local pages, tabs = {}, {}
  local pageTitle
  if standalone then
    pageTitle = Text(f, "", 76, "title")
    pageTitle:ClearAllPoints()
    pageTitle:SetPoint("TOPLEFT", 174, -76)
  end
  local function Page(key, height)
    if compact and key == "general" then
      local content = CreateFrame("Frame", nil, f)
      content:SetPoint("TOPLEFT", 174, -112)
      content:SetPoint("BOTTOMRIGHT", -36, 46)
      pages[key] = content
      return content
    end
    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", standalone and 174 or 16, compact and -112 or standalone and -122 or -144)
    scroll:SetPoint("BOTTOMRIGHT", -36, standalone and 46 or 42)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(514, height)
    scroll:SetScrollChild(content)
    scroll:Hide()
    pages[key] = scroll
    return content
  end
  local extraStanceRows = SupportsAssistStance() and 72 or 0
  local general = Page("general", 878 + extraStanceRows)
  local advanced = Page("advanced", compact and 340 or 596)
  local rules = Page("rules", 650)
  local diagnostics = Page("diagnostics", 790)
  if not compact then
    Panel(general, 0, 210)
    Panel(general, 214, 256)
    Panel(general, 474, 160)
    Panel(general, 644, 213 + extraStanceRows)
    Panel(advanced, 0, 210)
    Panel(advanced, 216, 360)
  end
  local function CancelCapture()
    if f.recallCapture then
      f.recallCapture:Hide()
      f.recallCapture:EnableKeyboard(false)
      f.refreshRecall()
    end
  end
  local function SelectTab(key)
    CancelCapture()
    for name, page in pairs(pages) do
      local tab = tabs[name]
      if name == key then page:Show(); tab:Disable()
      else page:Hide(); tab:Enable() end
      if tab.selection then
        if name == key then tab.selection:Show(); tab.marker:Show()
        else tab.selection:Hide(); tab.marker:Hide() end
      end
    end
    f.activeTab = key
    if pageTitle then pageTitle:SetText(tabs[key].label) end
  end
  for index, entry in ipairs({
    {"general", L.UI_GENERAL, "Ability_Hunter_BeastTaming"},
    {"advanced", L.UI_ADVANCED, "INV_Misc_Gear_01"},
    {"rules", L.UI_RULES, "INV_Misc_Note_01"},
    {"diagnostics", L.UI_DIAGNOSTICS, "INV_Misc_Spyglass_02"},
  }) do
    local key, label = entry[1], entry[2]
    local tab
    if standalone then
      tab = CreateFrame("Button", nil, f)
      tab:SetPoint("TOPLEFT", 10, -76 - (index - 1) * 42)
      tab:SetSize(138, 36)
      Fill(tab, "HIGHLIGHT", 0, palette.hover)
      tab.selection = Fill(tab, "BACKGROUND", 0, palette.active)
      local marker = tab:CreateTexture(nil, "ARTWORK")
      marker:SetPoint("TOPLEFT", 0, 0)
      marker:SetPoint("BOTTOMLEFT", 0, 0)
      marker:SetWidth(2)
      marker:SetColorTexture(unpack(palette.accent))
      tab.marker = marker
      local glyph = tab:CreateTexture(nil, "ARTWORK", nil, 1)
      glyph:SetPoint("LEFT", 9, 0)
      glyph:SetSize(16, 16)
      glyph:SetTexture("Interface\\Icons\\" .. entry[3])
      glyph:SetTexCoord(0.08, 0.92, 0.08, 0.92)
      local caption = Text(tab, label, 11)
      caption:ClearAllPoints()
      caption:SetPoint("TOPLEFT", 33, -11)
      caption:SetWidth(99)
      tab:SetScript("OnClick", function() SelectTab(key) end)
    else
      tab = Button(f, label, 16 + (index - 1) * 126, 106, 120, function() SelectTab(key) end)
    end
    tab.label = label
    tabs[key] = tab
  end
  f.selectTab = SelectTab
  local function KeepTarget(self)
    DB().keepTarget = self:GetChecked() and true or false
    Changed()
  end
  local function SetMode(value)
    DB().mode = value
    Refresh(true)
  end
  local function RestoreStance(self)
    DB().restoreStance = self:GetChecked() and true or false
    Changed()
  end
  local function SetStance(value)
    DB().stance = value
    Refresh(true)
  end
  local function SoftCC(self)
    DB().softCC = self:GetChecked() and true or false
    Changed()
  end

  local stanceChoices = {
    {"defensive", L.UI_DEFENSIVE}, {"passive", L.UI_PASSIVE},
  }
  if extraStanceRows > 0 then
    stanceChoices[#stanceChoices + 1] = {"assist", L.UI_ASSIST}
    stanceChoices[#stanceChoices + 1] = {"aggressive", L.UI_AGGRESSIVE}
  end
  local bindBtn, unbindBtn
  local function Unbind()
    CancelCapture()
    DB().recallKey = nil
    Changed()
  end
  if compact then
    f.enableCheck = Switch(Row(general, 0, L.UI_ENABLED), SetEnabled)
    f.modeSelector = Selector(Row(general, 48, L.UI_ATTACK_WHEN, L.UI_ATTACK_WHEN_HINT), {
      {MODE_HARM, L.UI_HARM_SHORT}, {MODE_ALL, L.UI_ALL_SHORT}, {MODE_CUSTOM, L.UI_CUSTOM_SHORT},
    }, function() return DB().mode end, SetMode)
    local recallRow = Row(general, 96, L.UI_RECALL, L.UI_RECALL_HINT)
    bindBtn = Button(recallRow, "", 224, 7, 146)
    unbindBtn = Button(recallRow, L.UI_CLEAR_SHORT, 376, 7, 84, Unbind)
    f.softCcCheck = Switch(Row(general, 144, L.UI_SOFTCC_SHORT, L.UI_SAFETY_HINT), SoftCC)
    f.keepTargetCheck = Switch(Row(general, 192, L.UI_KEEP_TARGET_SHORT, L.UI_KEEP_TARGET_HINT), KeepTarget)
  else
    Text(general, L.UI_TARGET_TITLE, 8, true)
    f.keepTargetCheck = Check(general, L.UI_KEEP_TARGET, 34, KeepTarget)
    Text(general, L.UI_KEEP_TARGET_HINT, 76)
    f.targetSummary = Text(general, "", 142)
    f.generalStatus = Text(general, "", 172)
    Text(general, L.UI_MODE, 220, true)
    f.modeChoices = Choices(general, 246, {
      {MODE_HARM, L.UI_HARM, L.UI_HARM_HINT},
      {MODE_ALL, L.UI_ALL, L.UI_ALL_HINT},
      {MODE_CUSTOM, L.UI_CUSTOM, L.UI_CUSTOM_HINT},
    }, function() return DB().mode end, SetMode)
    Text(general, L.UI_STANCE, 650, true)
    f.restoreStanceCheck = Check(general, L.UI_RESTORE, 676, RestoreStance)
    f.stanceChoices = Choices(general, 714, stanceChoices, function() return DB().stance end, SetStance)
    Text(general, L.UI_STANCE_HINT, 790 + extraStanceRows)
    Text(general, L.UI_RECALL, 478, true)
    Text(general, L.UI_RECALL_HINT, 504)
    f.recallText = Text(general, "", 552)
    bindBtn = Button(general, L.UI_BIND, 4, 580, 210)
    Button(general, L.UI_UNBIND, 224, 580, 210, Unbind)
  end
  f.bindButton = bindBtn
  local binderFrame = CreateFrame("Frame", nil, general)
  binderFrame:Hide()
  f.recallCapture = binderFrame
  binderFrame:SetScript("OnHide", function(self) self:EnableKeyboard(false) end)
  f.refreshRecall = function()
    local key = DB().recallKey
    if f.recallText then f.recallText:SetText(string.format(L.UI_BINDING, key or L.RECALL_UNBOUND)) end
    if not binderFrame:IsShown() then bindBtn:SetText(compact and (key or L.UI_BIND_SHORT) or L.UI_BIND) end
    if unbindBtn then
      if key then unbindBtn:Show() else unbindBtn:Hide() end
    end
  end
  bindBtn:SetScript("OnClick", function(self)
    if InCombatLockdown() then
      Print(L.CANNOT_BIND_COMBAT)
      return
    end
    self:SetText(L.PRESS_KEY)
    binderFrame:EnableKeyboard(true)
    if binderFrame.SetPropagateKeyboardInput then
      binderFrame:SetPropagateKeyboardInput(false)
    end
    binderFrame:SetScript("OnKeyDown", function(_, key)
      if key == "ESCAPE" then
        CancelCapture()
        return
      end
      -- Modifier-only presses (including the mac Command/Meta key) wait for
      -- the actual key before recording anything.
      if key == "UNKNOWN" or key == "LSHIFT" or key == "RSHIFT"
        or key == "LCTRL" or key == "RCTRL" or key == "LALT" or key == "RALT"
        or key == "LMETA" or key == "RMETA" or key == "COMMAND" then
        return
      end
      -- Blizzard clients may already deliver the composed binding name
      -- (for example "META-R" on mac); keep it as-is.
      local composed = key:match("^(SHIFT%-.-)$") or key:match("^(CTRL%-.-)$")
        or key:match("^(ALT%-.-)$") or key:match("^(META%-.-)$")
      local binding
      if composed then
        binding = composed
      else
        local parts = {}
        if IsShiftKeyDown() then parts[#parts + 1] = "SHIFT" end
        if IsControlKeyDown() then parts[#parts + 1] = "CTRL" end
        if IsAltKeyDown() then parts[#parts + 1] = "ALT" end
        if IsMetaKeyDown and IsMetaKeyDown() then parts[#parts + 1] = "META" end -- mac Command
        parts[#parts + 1] = key
        binding = table.concat(parts, "-")
      end
      ReportRecallConflict(binding)
      DB().recallKey = binding
      CancelCapture()
      Refresh(true)
      Print(string.format(L.RECALL_BOUND, binding))
      RefreshOptionsUI()
    end)
    binderFrame:Show()
  end)


  local function Howl(self)
    DB().softCCHowl = self:GetChecked() and true or false
    Changed()
  end
  local function Frost(self)
    DB().softCCFrostTrap = self:GetChecked() and true or false
    Changed()
  end
  local function Ticker(self)
    DB().statusTicker = self:GetChecked() and true or false
    RefreshOptionsUI()
  end
  local function SetMacroPolicy(value)
    DB().macroPolicy = value
    Refresh(true)
  end
  local macros = {
    {"auto", L.UI_AUTO, L.UI_AUTO_HINT}, {"attack", L.UI_ATTACK},
    {"recall", L.UI_RECALL_ACTION}, {"ignore", L.UI_IGNORE},
  }
  if compact then
    f.restoreStanceCheck = Switch(Row(advanced, 0, L.UI_RESTORE_SHORT, L.UI_STANCE_HINT), RestoreStance)
    f.stanceSelector = Selector(Row(advanced, 42, L.UI_STANCE_SHORT), stanceChoices,
      function() return DB().stance end, SetStance)
    f.howlCheck = Switch(Row(advanced, 84, L.HOWL_OPTION), Howl)
    f.frostCheck = Switch(Row(advanced, 126, L.FROST_OPTION), Frost)
    f.macroSelector = Selector(Row(advanced, 168, L.UI_MACROS_SHORT, L.UI_MACRO_HINT), macros,
      function() return DB().macroPolicy end, SetMacroPolicy)
    f.tickerCheck = Switch(Row(advanced, 210, L.UI_TICKER_SHORT, L.UI_TICKER_HINT), Ticker)

    Text(advanced, L.UI_WINDOW, 263, true)
    local windowRow = Row(advanced, 286, L.UI_WINDOW_SCALE)
    f.scaleSelector = Selector(windowRow, {
      {0.8, "80%"}, {0.9, "90%"}, {1, "100%"}, {1.1, "110%"}, {1.2, "120%"},
    }, function()
      local scale = tonumber(DB().optionsWindow.scale) or 1
      return scale >= 0.8 and scale <= 1.2 and scale or 1
    end, function(scale)
      DB().optionsWindow.scale = scale
      applyWindow()
    end)
    f.scaleSelector:SetWidth(146)
    local reset = Button(windowRow, L.UI_WINDOW_RESET, 376, 7, 84, function()
      DB().optionsWindow = nil
      applyWindow()
      RefreshOptionsUI()
    end)
    Hint(reset, L.UI_WINDOW_RESET, L.UI_WINDOW_RESET_HINT)
  else
    Text(advanced, L.UI_SAFETY, 8, true)
    Text(advanced, L.UI_SAFETY_HINT, 34)
    f.softCcCheck = Check(advanced, L.UI_SOFTCC, 86, SoftCC)
    f.howlCheck = Check(advanced, L.HOWL_OPTION, 124, Howl)
    f.frostCheck = Check(advanced, L.FROST_OPTION, 162, Frost)
    Text(advanced, L.UI_MACROS, 222, true)
    f.macroChoices = Choices(advanced, 246, macros, function() return DB().macroPolicy end, SetMacroPolicy)
    Text(advanced, L.UI_MACRO_HINT, 446)
    f.tickerCheck = Check(advanced, L.UI_TICKER, 478, Ticker)
    Text(advanced, L.UI_TICKER_HINT, 508)
  end
  f.statusText = Text(diagnostics, "", 8, true)
  f.refreshButton = Button(diagnostics, L.UI_REFRESH_BUTTON, 4, 62, 220, function()
    Refresh(false); RefreshOptionsUI()
  end)
  Text(diagnostics, L.UI_REFRESH_HINT, 98)
  Text(diagnostics, L.UI_BUTTON_NAME, 158, true)
  Text(diagnostics, L.UI_BUTTON_HINT, 182)
  local diagnosticName = CreateFrame("EditBox", nil, diagnostics, "InputBoxTemplate")
  diagnosticName:SetSize(480, 26); diagnosticName:SetPoint("TOPLEFT", 8, -232)
  diagnosticName:SetAutoFocus(false)
  diagnosticName:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  diagnosticName:SetScript("OnTextChanged", function() if f.clearDiagnostic then f.clearDiagnostic() end end)
  f.diagnosticName = diagnosticName
  f.diagnosticResult = Text(diagnostics, "", 306)
  local layoutDiagnostics
  f.testButton = Button(diagnostics, L.UI_TEST_BUTTON, 4, 268, 220, function()
    local _, _, result = InspectButton(diagnosticName:GetText())
    diagnosticName:ClearFocus(); f.diagnosticResult:SetText(result)
    layoutDiagnostics()
  end)
  f.lastButton = Button(diagnostics, L.UI_LAST_BUTTON, 234, 268, 250, function()
    if not lastActionButton then
      f.diagnosticResult:SetText(L.UI_NO_LAST_BUTTON)
    else
      diagnosticName:SetText(lastActionButton)
      diagnosticName:ClearFocus()
      local _, _, result = InspectButton(lastActionButton)
      f.diagnosticResult:SetText(result)
    end
    layoutDiagnostics()
  end)
  local debugTitle = Text(diagnostics, L.UI_DEBUG, 460, true)
  local function DebugRecording(self)
    SetDebugEnabled(self:GetChecked() and true or false); RefreshOptionsUI()
  end
  local debugRow, debugHint
  if compact then
    debugRow = Row(diagnostics, 376, L.UI_DEBUG_ENABLE, L.UI_DEBUG_HINT)
    f.debugCheck = Switch(debugRow, DebugRecording)
  else
    f.debugCheck = Check(diagnostics, L.UI_DEBUG_ENABLE, 486, DebugRecording)
    debugHint = Text(diagnostics, L.UI_DEBUG_HINT, 526)
  end
  f.reportButton = Button(diagnostics, L.UI_REPORT, 4, 596, 250, function()
    local name = diagnosticName:GetText():match("^%s*(.-)%s*$")
    diagnosticName:ClearFocus(); OpenDebugReport(name ~= "" and name or nil)
  end)
  f.clearDebugButton = Button(diagnostics, L.UI_DEBUG_CLEAR, 264, 596, 220, ClearDebugLog)
  layoutDiagnostics = function()
    local top = math.max(compact and 338 or 460, 306 + f.diagnosticResult:GetStringHeight() + (compact and 20 or 24))
    local function Move(element, x, y)
      element:ClearAllPoints(); element:SetPoint("TOPLEFT", x, -y)
    end
    Move(debugTitle, 4, top)
    Move(debugRow or f.debugCheck, 0, top + 26)
    if debugHint then Move(debugHint, 4, top + 66) end
    local buttonY = top + (compact and 78 or 136)
    Move(f.reportButton, 4, buttonY)
    Move(f.clearDebugButton, 264, buttonY)
    diagnostics:SetHeight(buttonY + 44)
  end
  f.clearDiagnostic = function()
    f.diagnosticResult:SetText("")
    layoutDiagnostics()
  end

  Text(rules, L.UI_RULES_HINT, 8)
  Text(rules, L.UI_NAME, 66, true)
  local ruleName = CreateFrame("EditBox", nil, rules, "InputBoxTemplate")
  ruleName:SetSize(270, 26); ruleName:SetPoint("TOPLEFT", 8, -90)
  ruleName:SetAutoFocus(false)
  ruleName:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  ruleName:SetScript("OnTextChanged", function() if f.ruleNotice then f.ruleNotice:SetText("") end end)
  f.ruleName = ruleName
  local ruleMode = "ignore"
  local function LoadRuleMacro(name)
    ruleName:SetText(name)
    ruleMode = DB().rules[name] or DB().rules[name:lower()] or "ignore"
    ruleName:ClearFocus()
    f.ruleNotice:SetText("")
    RefreshOptionsUI()
  end
  local function ReceiveRuleMacro()
    if not GetCursorInfo then return end
    local kind, id = GetCursorInfo()
    if kind ~= "macro" or not id then return end
    local name = GetMacroInfo(id)
    if type(name) ~= "string" or name == "" then return end
    LoadRuleMacro(name)
    f.ruleNotice:SetText(L.UI_MACRO_PICKED)
    -- Keep the cursor intact: a macro picked up from an action bar may have
    -- been removed from its slot, which only the player can safely restore.
  end
  ruleName:SetScript("OnReceiveDrag", ReceiveRuleMacro)
  ruleName:SetScript("OnMouseDown", ReceiveRuleMacro)
  local characterMacroOffset = Constants and Constants.MacroConsts and Constants.MacroConsts.MAX_ACCOUNT_MACROS
    or MAX_ACCOUNT_MACROS
  local canChooseMacro = MenuUtil and MenuUtil.CreateContextMenu and GetNumMacros and characterMacroOffset
  f.ruleDrop = Button(rules, canChooseMacro and L.UI_CHOOSE_MACRO or L.UI_DROP_MACRO, 290, 90, 198, function(button)
    if GetCursorInfo and GetCursorInfo() then
      ReceiveRuleMacro()
      return
    end
    if not canChooseMacro then return end
    MenuUtil.CreateContextMenu(button, function(_, menu)
      local accountCount, characterCount = GetNumMacros()
      local names, seen = {}, {}
      for i = 1, accountCount + characterCount do
        local index = i <= accountCount and i or characterMacroOffset + i - accountCount
        local name = GetMacroInfo(index)
        local key = name and name:lower()
        if key and key:find("%S") and not seen[key] then
          seen[key] = true
          names[#names + 1] = name
        end
      end
      if #names == 0 then
        menu:CreateTitle(L.UI_NO_MACROS)
        return
      end
      table.sort(names)
      menu:SetScrollMode(320)
      for _, name in ipairs(names) do
        menu:CreateButton(name, LoadRuleMacro, name)
      end
    end)
  end)
  f.ruleDrop:SetScript("OnReceiveDrag", ReceiveRuleMacro)
  local policyLabels = {attack=L.UI_ATTACK, recall=L.UI_RECALL_ACTION, ignore=L.UI_IGNORE}
  local ruleChoices = {
    {"attack", L.UI_ATTACK}, {"recall", L.UI_RECALL_ACTION},
    {"ignore", L.UI_IGNORE}, {"clear", L.UI_DEFAULT},
  }
  local function GetRuleMode() return ruleMode end
  local function SetRuleMode(value) ruleMode = value end
  if compact then
    ruleChoices[4][2] = L.UI_RULE_REMOVE
    f.ruleSelector = Selector(Row(rules, 128, L.UI_RULE_ACTION), ruleChoices, GetRuleMode, SetRuleMode)
  else
    f.ruleChoices = Choices(rules, 126, ruleChoices, GetRuleMode, SetRuleMode)
  end
  local ruleSaveY = compact and 180 or 274
  local ruleListY = compact and 284 or 400
  f.ruleNotice = Text(rules, "", ruleSaveY + 32)
  f.ruleApply = Button(rules, L.UI_SAVE, 4, ruleSaveY, 210, function()
    local name = ruleName:GetText():match("^%s*(.-)%s*$")
    if name == "" then f.ruleNotice:SetText(L.UI_ENTER_NAME); return end
    DB().rules[name] = nil
    DB().rules[name:lower()] = ruleMode ~= "clear" and ruleMode or nil
    ruleName:ClearFocus()
    Changed()
    f.ruleNotice:SetText(string.format(ruleMode == "clear" and L.UI_REMOVED_NOTICE or L.UI_SAVED_NOTICE, name))
  end)
  if compact then
    f.ruleApply:GetFontString():SetTextColor(unpack(palette.accent))
    f.selectors[#f.selectors + 1] = function()
      f.ruleApply:SetText(ruleMode == "clear" and L.UI_RULE_REMOVE or L.UI_SAVE)
    end
  end
  Text(rules, L.UI_SAVED, ruleListY - 30, true)
  local empty = Text(rules, L.UI_EMPTY, ruleListY + 2)
  local rows = {}
  local exclusions = CreateFrame("Frame", nil, rules)
  exclusions:SetSize(514, 220)
  Text(exclusions, L.UI_EXCLUSIONS, 0, true)
  Text(exclusions, L.UI_EXCLUSIONS_HINT, 26)
  local excludedName = CreateFrame("EditBox", nil, exclusions, "InputBoxTemplate")
  excludedName:SetSize(480, 26); excludedName:SetPoint("TOPLEFT", 8, -72)
  excludedName:SetAutoFocus(false)
  excludedName:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  f.excludedName = excludedName
  local exclusionNotice = Text(exclusions, "", 140)
  local excludedText = Text(exclusions, "", 172)
  local function Exclude(add)
    local name = excludedName:GetText():match("^%s*(.-)%s*$")
    if name == "" then exclusionNotice:SetText(L.UI_ENTER_NAME); return end
    DB().blacklist[name] = nil
    DB().blacklist[name:lower()] = add and true or nil
    excludedName:ClearFocus(); Changed()
    exclusionNotice:SetText(string.format(add and L.UI_SAVED_NOTICE or L.UI_REMOVED_NOTICE, name))
  end
  f.excludeAdd = Button(exclusions, L.UI_ADD, 4, 106, 210, function() Exclude(true) end)
  f.excludeRemove = Button(exclusions, L.UI_REMOVE, 224, 106, 210, function() Exclude(false) end)
  f.updateRuleList = function()
    local names = {}
    for name in pairs(DB().rules) do names[#names + 1] = name end
    table.sort(names)
    for i, name in ipairs(names) do
      if not rows[i] then rows[i] = Button(rules, "", 4, ruleListY + (i - 1) * 32, 488) end
      local row = rows[i]
      row:SetText(name .. " — " .. (policyLabels[DB().rules[name]] or DB().rules[name]))
      row:SetScript("OnClick", function()
        ruleName:SetText(name); ruleMode = DB().rules[name]
        f.ruleNotice:SetText(""); RefreshOptionsUI()
        pages.rules:SetVerticalScroll(0)
      end)
      row:Show()
    end
    for i = #names + 1, #rows do rows[i]:Hide() end
    if #names == 0 then empty:Show() else empty:Hide() end
    f.ruleRows = rows
    local bottom = ruleListY + 30 + math.max(1, #names) * 32
    exclusions:ClearAllPoints(); exclusions:SetPoint("TOPLEFT", 0, -bottom)
    local blocked = {}
    for name in pairs(DB().blacklist) do blocked[#blocked + 1] = name end
    table.sort(blocked)
    excludedText:SetText(#blocked > 0 and table.concat(blocked, ", ") or L.UI_NO_EXCLUSIONS)
    -- Measure after setting the list so arbitrarily long exclusions remain scrollable.
    local listHeight = excludedText:GetStringHeight()
    rules:SetHeight(bottom + 180 + listHeight + 24)
  end
  if standalone then
    f.windowStatus = f:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    f.windowStatus:SetPoint("BOTTOMLEFT", 174, 17)
    f.windowStatus:SetPoint("BOTTOMRIGHT", -36, 17)
    f.windowStatus:SetJustifyH("LEFT")
    f.windowStatus:SetTextColor(unpack(palette.accent))
    local version = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    version:SetPoint("BOTTOMLEFT", 16, 17)
    version:SetText("v" .. VERSION)
    version:SetTextColor(unpack(palette.muted))
  else
    local footer = f:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    footer:SetPoint("BOTTOMLEFT", 16, 12)
    footer:SetPoint("BOTTOMRIGHT", -16, 12)
    footer:SetJustifyH("LEFT"); footer:SetText(L.UI_AUTOSAVE)
  end
  f:SetScript("OnShow", RefreshOptionsUI)
  f:SetScript("OnHide", function()
    if standalone then f:StopMovingOrSizing() end
    CancelCapture(); ruleName:ClearFocus(); excludedName:ClearFocus(); diagnosticName:ClearFocus()
  end)
  optionsFrame = f
  SelectTab("general")
  RefreshOptionsUI()
  return f
end

local function RegisterOptionsPanel()
  local panel = CreateOptions()
  if settingsCategory then
    return
  end

  local hasSettings = Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory
  if not hasSettings and not InterfaceOptions_AddCategory then return end
  if Compat and Compat.isForever then
    -- Keep Blizzard's AddOns entry as a launcher for the independent window.
    local window = panel
    panel = CreateFrame("Frame", "PetAssistSettingsLauncher")
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(window.name)
    local open = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    open:SetPoint("TOPLEFT", 16, -52)
    open:SetSize(230, 28)
    open:SetText(L.UI_OPEN_SETTINGS)
    open:SetScript("OnClick", function() window:Show() end)
    panel.name = window.name
  end
  if hasSettings then
    settingsCategory = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(settingsCategory)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
    settingsCategory = panel
  end
end

local function ToggleOptions()
  RegisterOptionsPanel()
  if Compat and Compat.isForever then
    optionsFrame:Show()
    return
  end
  RefreshOptionsUI()

  if settingsCategory and Settings and Settings.OpenToCategory then
    -- Classic Era accepts category ID; some builds accept the category object
    if settingsCategory.GetID then
      Settings.OpenToCategory(settingsCategory:GetID())
    else
      Settings.OpenToCategory(settingsCategory)
    end
    return
  end

  if InterfaceOptionsFrame_OpenToCategory then
    InterfaceOptionsFrame_OpenToCategory(optionsFrame)
    InterfaceOptionsFrame_OpenToCategory(optionsFrame) -- Classic quirk: call twice
    return
  end

  -- Fallback: show panel as floating window
  if not optionsFrame:GetParent() or optionsFrame:GetParent() == UIParent then
    optionsFrame:SetParent(UIParent)
    optionsFrame:ClearAllPoints()
    optionsFrame:SetSize(600, 600)
    optionsFrame:SetPoint("CENTER")
    optionsFrame:SetFrameStrata("DIALOG")
  end
  optionsFrame:Show()
end

-- Blizzard resolves the compartment callback by its global name from the TOC.
function PetAssist_CompartmentClick()
  ToggleOptions()
end

-- ---------------------------------------------------------------------------
-- Events
-- ---------------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
eventFrame:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
eventFrame:RegisterEvent("UPDATE_BINDINGS")
eventFrame:RegisterEvent("UPDATE_MACROS")
eventFrame:RegisterEvent("CVAR_UPDATE")
eventFrame:RegisterEvent("UNIT_PET")
for _, event in ipairs({"PLAYER_REGEN_DISABLED", "UI_ERROR_MESSAGE", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN",
  "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_SUCCEEDED", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED"}) do
  eventFrame:RegisterEvent(event)
end

eventFrame:SetScript("OnEvent", function(_, event, arg1, arg2, arg3)
  if event == "UI_ERROR_MESSAGE" then
    DebugRecord("game-error", "id=" .. Identifier(arg1)) -- never record free-form error text
    return
  elseif event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
    DebugRecord(event, "addon=" .. Identifier(arg1) .. " function=" .. Identifier(arg2))
    return
  elseif event:find("^UNIT_SPELLCAST_") then
    if arg1 == "player" then DebugRecord(event, "spell=" .. Identifier(arg3)) end -- skip cast GUID
    return
  elseif event == "PLAYER_REGEN_DISABLED" then
    DebugRecord("combat", "enter"); RefreshOptionsUI(); return
  end
  if event == "PLAYER_REGEN_ENABLED" then DebugRecord("combat", "leave") end
  if event == "ADDON_LOADED" then
    if arg1 == ADDON_NAME then
      -- Detect class
      local _, class = UnitClass("player")
      isHunterOrWarlock = (class == "HUNTER" or class == "WARLOCK")
      
      DB()
      Diagnostics()
      DebugRecord("session", "version=" .. VERSION .. " locale=" .. locale)
      RebuildBlockedNames()
      RegisterOptionsPanel()
    end
    return
  end

  if event == "CVAR_UPDATE" then
    if arg1 == "ActionButtonUseKeyDown" then
      if InCombatLockdown() then pendingRefresh = true else SyncKeyDownAttr() end
      RefreshOptionsUI()
    end
    return
  end

  if event == "PLAYER_ENTERING_WORLD" then
    if not isHunterOrWarlock then
      if not hasShownClassWarning then
        Print(L.CLASS_NOT_SUPPORTED)
        hasShownClassWarning = true
      end
      return
    end
    
    local dbEnter = DB()
    if dbEnter.welcomeShown ~= true then
      dbEnter.welcomeShown = true
      C_Timer.After(3.0, ShowWelcome)
    end
    if dbEnter.enabled then
      C_Timer.After(0.75, function()
        -- Only print on first login
        Refresh(not firstLogin)
        RefreshOptionsUI()
        firstLogin = false
      end)
      -- Late scan for Dominos/ElvUI that load after us
      C_Timer.After(2.5, function()
        if DB().enabled and not InCombatLockdown() then
          ScanExtraButtons()
        end
      end)
    end
    return
  end

  if event == "PLAYER_REGEN_ENABLED" then
    if pendingRefresh then
      Refresh(true)
    end
    RefreshOptionsUI()
    return
  end

  if event == "UNIT_PET" and arg1 ~= "player" then
    return
  end

  if not DB().enabled or not isHunterOrWarlock then
    return
  end

  -- Debounce rapid action bar events
  if event == "ACTIONBAR_SLOT_CHANGED" or event == "ACTIONBAR_PAGE_CHANGED" or event == "UPDATE_MACROS" then
    if InCombatLockdown() then
      pendingRefresh = true
      RefreshOptionsUI()
      return
    end
    DebouncedRefresh()
    RefreshOptionsUI()
    return
  end

  if InCombatLockdown() then
    pendingRefresh = true
    RefreshOptionsUI()
    return
  end

  Apply()
  RefreshOptionsUI()
end)

-- ---------------------------------------------------------------------------
-- Slash commands
-- ---------------------------------------------------------------------------

SLASH_PETASSIST1 = "/petassist"
SLASH_PETASSIST2 = "/pa"
SlashCmdList.PETASSIST = function(msg)
  local db = DB()
  msg = (msg or ""):match("^%s*(.-)%s*$") or ""
  local cmd, rest = msg:match("^(%S+)%s*(.-)$")
  cmd = cmd and cmd:lower() or ""
  rest = rest or ""

  if cmd == "debug" or cmd == "отладка" then
    if rest == "on" then SetDebugEnabled(true)
    elseif rest == "off" then SetDebugEnabled(false)
    elseif rest == "clear" then ClearDebugLog()
    else Print(L.DEBUG_USAGE) end
    RefreshOptionsUI()
  elseif cmd == "report" or cmd == "отчёт" or cmd == "отчет" then
    OpenDebugReport(rest ~= "" and rest or nil)
  elseif cmd == "" or cmd == "help" or cmd == "помощь" then
    Print(L.SLASH_HELP)
    Print(L.DEBUG_USAGE)
    Print(string.format(L.SLASH_MODE_STATUS, 
      ModeLabel(db.mode),
      (db.softCC ~= false and "on" or "off"),
      (db.restoreStance ~= false and "on" or "off")))
  elseif cmd == "on" or cmd == "вкл" then
    db.enabled = true
    Refresh(false)
  elseif cmd == "off" or cmd == "выкл" then
    db.enabled = false
    if not InCombatLockdown() then
      ClearOverrideBindings(binder)
      header:SetAttribute("pa_enabled", false)
      UnwrapButtons()
    else
      pendingRefresh = true
    end
    Print(L.ADDON_DISABLED)
  elseif cmd == "refresh" or cmd == "rewrap" or cmd == "обновить" then
    Refresh(false)
  elseif cmd == "config" or cmd == "options" or cmd == "настройки" then
    ToggleOptions()
  elseif cmd == "softcc" or cmd == "cc" then
    local m = rest:lower()
    if m == "on" or m == "вкл" or m == "1" then
      db.softCC = true
    elseif m == "off" or m == "выкл" or m == "0" then
      db.softCC = false
    else
      db.softCC = not (db.softCC ~= false)
    end
    Refresh(false)
    Print(string.format(L.SOFTCC_TOGGLE, db.softCC and L.SOFTCC_ON_DESC or L.SOFTCC_OFF_DESC))
  elseif cmd == "stance" or cmd == "стойка" then
    local m = rest:lower()
    if m == "on" or m == "вкл" or m == "1" then
      db.restoreStance = true
    elseif m == "off" or m == "выкл" or m == "0" then
      db.restoreStance = false
    elseif m == "passive" or m == "defensive"
      or ((m == "assist" or m == "aggressive") and SupportsAssistStance()) then
      db.stance = m
      db.restoreStance = true
    elseif m == "" then
      db.restoreStance = not (db.restoreStance ~= false)
    else
      Print(string.format(L.STANCE_USAGE, SupportsAssistStance() and "|assist|aggressive" or ""))
      return
    end
    Refresh(false)
    Print(string.format(L.STANCE_TOGGLE, db.restoreStance and db.stance or "off"))
  elseif cmd == "keeptarget" then
    local value = rest:lower()
    if value ~= "on" and value ~= "off" then Print(L.KEEP_TARGET_USAGE); return end
    db.keepTarget = value == "on"
    Refresh(true)
    Print(string.format(L.KEEP_TARGET_STATUS, value))
    RefreshOptionsUI()
  elseif cmd == "macros" then
    local policy = rest:lower()
    if policy ~= "auto" and RULE_ACTIONS[policy] == nil then Print(L.MACRO_USAGE); return end
    db.macroPolicy = policy
    Refresh(true)
    Print(string.format(L.MACRO_BUTTON, policy))
  elseif cmd == "howl" or cmd == "frost" then
    local value = rest:lower()
    if value ~= "on" and value ~= "off" then Print(string.format(L.OPTION_USAGE, cmd)); return end
    db[cmd == "howl" and "softCCHowl" or "softCCFrostTrap"] = value == "on"
    Refresh(true)
  elseif cmd == "rule" then
    local policy, name = rest:match("^(%S+)%s+(.+)$")
    policy = policy and policy:lower()
    if not name or (policy ~= "clear" and RULE_ACTIONS[policy] == nil) then
      Print(L.RULE_USAGE)
      return
    end
    db.rules[name] = nil
    db.rules[name:lower()] = policy ~= "clear" and policy or nil
    Refresh(true)
    Print(string.format(L.RULE_SAVED, name, policy))
  elseif cmd == "rules" then
    local names = {}
    for name in pairs(db.rules) do names[#names + 1] = name end
    table.sort(names)
    for _, name in ipairs(names) do Print(string.format(L.RULE_LIST, name, db.rules[name])) end
  elseif cmd == "mode" or cmd == "режим" then
    local m = rest:lower()
    if m == MODE_ALL or m == MODE_HARM or m == MODE_CUSTOM then
      db.mode = m
      Refresh(false)
      Print(string.format(L.MODE_CHANGED, ModeLabel(m)))
    else
      Print(string.format(L.USAGE_MODE, tostring(db.mode)))
    end
  elseif cmd == "block" or cmd == "блок" then
    if rest == "" then
      Print(L.USAGE_BLOCK)
      return
    end
    db.blacklist[rest] = nil
    db.blacklist[rest:lower()] = true
    if db.mode ~= MODE_CUSTOM then
      Print(L.BLOCK_ADDED)
    end
    Refresh(true)
    Print(string.format(L.BLOCKED, rest))
  elseif cmd == "unblock" or cmd == "разблок" then
    if rest == "" then
      Print(L.USAGE_UNBLOCK)
      return
    end
    db.blacklist[rest] = nil
    db.blacklist[rest:lower()] = nil
    Refresh(true)
    Print(string.format(L.UNBLOCKED, rest))
  elseif cmd == "ticker" or cmd == "пометки" or cmd == "индикатор" then
    local value = rest:lower()
    if value ~= "on" and value ~= "off" then
      Print(L.TICKER_USAGE)
      return
    end
    db.statusTicker = value == "on"
    Print(string.format(L.TICKER_STATUS, value))
  elseif cmd == "welcome" or cmd == "приветствие" then
    if rest:lower() == "reset" or rest:lower() == "сброс" then
      db.welcomeShown = false
      Print(L.WELCOME_1)
      return
    end
    ShowWelcome()
  elseif cmd == "recall" or cmd == "отзыв" then
    if rest == "" or rest:lower() == "clear" or rest:lower() == "сброс" then
      db.recallKey = nil
      Refresh(true)
      Print(L.RECALL_BIND_USAGE)
    else
      db.recallKey = rest:upper():gsub("%s+", "")
      ReportRecallConflict(db.recallKey)
      Refresh(true)
      Print(string.format(L.RECALL_BOUND, db.recallKey))
    end
  elseif cmd == "test" or cmd == "тест" then
    local detail, native, result = InspectButton(rest)
    if not detail then Print(result); return end
    Print(detail)
    Print(native)
  elseif cmd == "status" or cmd == "статус" then
    local statusText = db.enabled and string.format(L.STATUS_ENABLED, VERSION) or L.STATUS_DISABLED
    Print(string.format(L.STATUS_OUTPUT,
      statusText,
      ModeLabel(db.mode),
      (db.softCC ~= false and "on" or "off"),
      (db.restoreStance ~= false and "on" or "off")))
  else
    Print(L.UNKNOWN_COMMAND)
  end
  RefreshOptionsUI()
end
