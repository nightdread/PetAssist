# PetAssist

Pet control for **Warlocks and Hunters** in **WoW Forever** and **Classic Era**. Recall your pet when you use crowd control, send it to attack with selected action-bar abilities, and set exceptions for spells and macros.

## Install

Download the package for your client from [CurseForge](https://www.curseforge.com/wow/addons/petassist/files). To install manually, extract the `PetAssist` folder into `Interface/AddOns` under `_forever_` (or `_classic_beta_`, depending on your Forever installation) or `_classic_era_`. Restart the client and enable PetAssist at character selection if needed.

## Settings

Run **`/pa config`**. In Forever, this opens a separate window with navigation on the left. You can also open it from the addon menu by the minimap or from **Esc → Options → AddOns → PetAssist → Open PetAssist**. Drag the title bar to move the window. Close it with **Esc** or **×**. In Classic Era, `/pa config` opens the game's AddOns settings page.

| Section | Controls |
|---|---|
| **General** | Enable PetAssist, select the attack mode, assign Recall, toggle SoftCC Guard and keep the pet's target |
| **Advanced** | Preferred stance, optional crowd-control spells, macro policy, action notes and window scale |
| **Rules** | Spell and macro overrides and custom exclusions |
| **Diagnostics** | Addon status, button inspector, action-bar refresh and diagnostic reports |

In Forever, the main controls fit on one screen. Hover over **?** for details. Window position and scale are saved for your character. Reset both in **Advanced → Window**. In Classic Era, the preferred stance is in **General** and SoftCC Guard is in **Advanced**.

Preferences save automatically. For spell and macro overrides, click **Save rule**. If action-bar changes are waiting for combat to end, the Forever window shows a notice at the bottom.

## Pet controls

- **Recall key.** Assign a key in **General** or use `/pa recall SHIFT-F`. Recall sends **Passive + Follow**. PetAssist warns if the key overrides an existing binding. Clear it in General or with `/pa recall clear`. On macOS, `/pa recall META-R` binds Command+R.
- **SoftCC Guard.** Enabled by default. Fear, Banish, Death Coil, Enslave Demon, Scare Beast, Freezing Trap, Wyvern Sting and Scatter Shot recall the pet. Howl of Terror and Frost Trap are opt-in under **Advanced**. After crowd control, an eligible action can send the pet in again.
- **Preferred stance.** Restoration is enabled by default. Select **Defensive** or **Passive**, with **Assist** and **Aggressive** also available in Forever. On Forever build 1.60.1.70862, the fallback `/petdefensive` command can fail to switch stance when the client lacks the Defensive Assist command.
- **Keep pet target.** Experimental and off by default. With a living pet target, PetAssist skips a new attack order. Stance behavior, manual pet commands and SoftCC recall still apply.
- **Action notes.** PetAssist can show a brief attack or recall message above the pet frame. Toggle it in **Advanced** or with `/pa ticker on|off`. Notes report commands sent. The spell may still fail or be out of range.

### Attack modes

| Mode | When PetAssist sends the pet |
|---|---|
| **harm** (default) | Known harmful spells, including damage spells, DoTs and curses |
| **all** | Spells and items, subject to SoftCC Guard and rules |
| **custom** | Eligible actions except names added to custom exclusions |

PetAssist acts when you press an action-bar button, then forwards the original slot action. Attack commands use your current living enemy target. Spellbook casts are outside this action-bar integration.

### Spell and macro rules

Enter a localized spell name or exact macro name under **Rules**, choose a policy and save. Select a saved rule to edit it or choose default behavior to remove it. A spell and macro with the same name share the rule. For non-Latin names, use the spelling shown by the client.

In Forever, use **Choose macro** to select an account or character macro, or drag its icon from the macro window or action bar into the name field. Return an action-bar icon to its slot after selection. Rules follow the macro name across slots. To send the pet from a `/castsequence`, select that macro and save **Send pet to attack**.

The **auto** macro policy recognizes a single unconditional `/cast`, with optional rank and `#showtooltip`. Conditional macros, `/castsequence`, `/use` and macros with additional commands are ignored by default. Choose an explicit macro rule or set a default macro policy in **Advanced**. A macro with its own `/pet...` command controls the pet itself. PetAssist's automatic attack uses `@target` even if the macro casts at `@mouseover`. The original macro body and spell rank are preserved.

## Commands

| Command | Purpose |
|---|---|
| `/pa` or `/petassist` | Show help |
| `/pa config` | Open settings |
| `/pa on` / `/pa off` | Enable or disable PetAssist |
| `/pa mode all\|harm\|custom` | Change attack mode |
| `/pa softcc on\|off` | Toggle SoftCC Guard |
| `/pa howl on\|off` / `/pa frost on\|off` | Include Howl of Terror or Frost Trap in SoftCC |
| `/pa stance on\|off\|defensive\|passive\|assist\|aggressive` | Toggle stance restoration or select a stance |
| `/pa keeptarget on\|off` | Keep the pet's current living target |
| `/pa recall SHIFT-F` / `/pa recall clear` | Assign or clear Recall |
| `/pa macros auto\|attack\|recall\|ignore` | Set the default macro policy |
| `/pa rule attack\|recall\|ignore\|clear Name` / `/pa rules` | Manage or list spell and macro rules |
| `/pa block Name` / `/pa unblock Name` | Add or remove a custom exclusion |
| `/pa ticker on\|off` | Toggle action notes |
| `/pa welcome [reset]` | Show setup tips or restore the first-login prompt |
| `/pa status` / `/pa refresh` | Show status or rebuild action-bar bindings |
| `/pa test [ButtonName]` | Inspect a button, defaulting to `ActionButton1` |
| `/pa debug on\|off\|clear` / `/pa report [ButtonName]` | Manage diagnostic recording or open a report |

## Troubleshooting

1. Check that PetAssist is enabled, you have a living pet, and your target is a living enemy. Press the ability from the character's action bar.
2. In **Diagnostics**, choose **Last button** after pressing the affected action, or run `/pa test ActionButton1` with the relevant button name. Inspection reads the current page of the selected button.
3. For a report, enable recording, reproduce the issue, then open the report from **Diagnostics** or with `/pa report ActionButton2`. Copy it into a [GitHub issue](https://github.com/nightdread/PetAssist/issues) with the ability, mouse or key input, and whether you were in combat. Turn recording off when finished.
4. If the client shows a Lua error, enable `/console scriptErrors 1` and include the error separately.

Recording is off by default. The log keeps up to 100 events across `/reload`. Reports include build, settings, action slots, cast outcomes and recorded blocked actions. They omit character names, chat, macro bodies and names, and custom rule names. Reports are shared manually.

## Compatibility

| Client | TOC | Interface |
|---|---|---|
| WoW Forever | `PetAssist_Camelot.toc` | `16001` |
| Classic Era | `PetAssist.toc` | `11509` |

PetAssist supports Blizzard action bars and action-slot buttons from Dominos, Bartender4 and ElvUI. Third-party bar behavior can vary by client build. If secure action-bar handling is unavailable on Forever, PetAssist reports it in chat and Recall remains available.

The new window text is available in English and Russian, with English fallback for other locales. Existing translations also cover German, French, Spanish, Brazilian Portuguese, Italian, Korean, Simplified Chinese and Traditional Chinese.

## Development and publishing

Run `python3 -m pip install lupa==2.8` and `python3 tests/run.py`. The Lua 5.1 suite covers action dispatch, macro forwarding, settings and client load paths. Use `python3 tests/run.py --archive /path/to/PetAssist.zip` to verify a package, or `--addon-source /path/to/PetAssist.lua` to inspect an installed Lua file. See the [in-game checklist](tests/IN_GAME.md) for real-client checks.

Pushing a version tag starts the [release workflow](.github/workflows/release.yml). It builds and validates the Forever ZIP, extracts the matching section of [CHANGELOG.md](CHANGELOG.md), and uploads to CurseForge using `CF_API_KEY`. For a Classic Era publication, run the workflow from the version tag and select `classic`.
