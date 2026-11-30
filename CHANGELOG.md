# Changelog

## 1.12.0

- **Redesigned settings for WoW Forever.** Enable PetAssist, choose when to attack, assign Recall, and adjust crowd-control and target behavior on one screen.
- **Simpler controls.** Use switches for on/off settings, dropdowns for attack modes, stances, and rule actions, and `?` tooltips for details.
- **Saved window position and scale.** Adjust the scale or reset the window in **Advanced → Window**.

Automated checks passed for Forever and Classic Era. The new interface still needs an in-game check on Forever.

## 1.11.0

- **Settings redesign for WoW Forever.** The settings now open in a separate, movable window with sidebar navigation, quick access to the Recall key, and a status line for pending changes.

Automated checks passed for Forever and Classic Era. The new window still needs an in-game check on Forever.

## 1.10.0

### New in WoW Forever

- **Choose a macro for a rule.** Select an account or character macro in **PetAssist → Rules → Choose macro**. Saved rules follow the macro name across action-bar slots.
- **Drag in a macro.** Drop its icon from the macro window or action bar onto the name field. If you picked it up from the action bar, return the icon to the bar.
- **Configure a `/castsequence` macro.** Select it in Rules, choose **Send pet to attack**, and save. Pressing the macro issues the pet attack command.

The macro picker, both drag sources, and `/castsequence` with pet attack were confirmed in WoW Forever on 1.10.0-alpha.1, including execution in combat.

## 1.10.0-alpha.1

### New in the WoW Forever alpha

- **Choose a macro for a rule.** Open **PetAssist → Rules → Choose macro** to select an account or character macro. Save a rule by name and use the macro in any action-bar slot.
- **Drag in a macro.** Drop an icon from the macro window or action bar onto the name field to fill it in. If you picked up the icon from an action bar, return it to the bar before using the macro again.
- **Set up a `/castsequence` rule.** Choose the macro, select **Send pet to attack**, and click **Save rule**. PetAssist issues the attack command when you press the macro.

Automated checks cover macro selection and rule dispatch. The new controls still need testing in WoW Forever.

## 1.9.4

### New

- **Pet status notes:** See a brief message above the pet frame when PetAssist sends an attack or recall command. You can turn these messages off in Advanced settings.
- **Getting started:** New Hunters and Warlocks receive a short introduction to PetAssist and its Recall key.

### Fixed

- **Recall on macOS:** Command key combinations can now be assigned correctly in the settings.

## 1.9.3

- Added the Aggressive preferred stance for WoW Forever.
- Improved Defensive stance handling on supported Forever clients.
- Fixed an issue that could prevent action-bar abilities from casting when applying the preferred stance on Forever.

## 1.9.2

- Added PetAssist to the minimap addon menu for easier access to settings.

## 1.9.1

- Made settings easier to navigate with grouped sections and clearer choices.
- Added a shortcut to inspect the last connected action-bar button.
- Fixed duplicate version numbers in startup and status messages.

## 1.9.0

- Reorganized settings into General, Advanced, Rules and Diagnostics.
- Added graphical controls for refreshing action bars, inspecting buttons and creating diagnostic reports.
- Made it clearer when changes are waiting for combat to end.

## 1.8.0

- Added the experimental **Keep Target** option, which avoids sending a new PetAssist attack command while your pet has a living target. Pet stances and other commands may still change its target.
- Added separate downloads for Classic Era and WoW Forever.

## 1.7.1

- Clarified how attack modes, custom rules and crowd-control protection interact.
- Added troubleshooting tips to the settings and documentation.

## 1.7.0

- Added experimental support for WoW Forever, including the Assist pet stance.
- Kept the Recall key available if action-bar assistance is unavailable on a Forever client.

## 1.6.2

- Fixed an issue where a pet could attack while the player's ability failed to cast.
- Added optional diagnostic recording and a copyable report to help troubleshoot problems.

## 1.6.1

- Fixed blocked casts when the action-bar key-down option was enabled.
- Improved the settings layout, rule editor and Recall key assignment.

## 1.6.0

- Improved support for spell ranks, action-bar pages and existing macros.
- Added preferred pet stances and custom rules for spells and macros.
- Added options for Howl of Terror and Frost Trap, plus Recall key conflict notifications.

## 1.5.1

- Added more client-language translations, with English fallback for missing text.
- Improved auto-attack detection across languages.

## 1.5.0

- Added support for the exact spell rank placed on the action bar.
- Added preferred stance restoration and English and Russian interface text.
- Improved spell exclusions for Hunters and Warlocks.

## 1.4.0

- Added SoftCC Guard to recall the pet when using supported crowd-control abilities.

## 1.3.2

- Fixed pet attacks with damage-over-time spells and improved mode descriptions.

## 1.3.1

- Added PetAssist to the game's addon settings.

## 1.3.0

- Added attack modes, spell exclusions and a configurable Recall key.
- Added support for action buttons from Dominos, Bartender4 and ElvUI.

## 1.2.3

- Fixed unnecessary out-of-range messages when casting spells.

## 1.2.2

- Restored pet attacks from action-bar keybinds and improved auto-attack behavior.

## 1.2.1

- Fixed auto-attack behavior and duplicate pet commands on key release.

## 1.2.0

- Improved action-bar and keybinding support for pet commands.

## 1.1.0

- Tested an early approach to secure pet commands.

## 1.0.0

- First PetAssist release.
