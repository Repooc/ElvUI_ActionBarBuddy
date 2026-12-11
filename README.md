[![Discord](https://img.shields.io/discord/1162274244487561216?style=for-the-badge&logo=discord&label=Discord)](https://repoocreforged.dev/discord) [![GitHub Repo stars](https://img.shields.io/github/stars/repooc/ElvUI_ActionBarBuddy?style=for-the-badge&logo=github)](https://github.com/Repooc/ElvUI_ActionBarBuddy)

# ActionBar Buddy (ElvUI Plugin)

[![CurseForge Game Versions](https://img.shields.io/curseforge/game-versions/614378?style=for-the-badge&logo=curseforge)](https://curseforge.com/wow/addons/actionbar-buddy-elvui-plugin) [![Version (CF)](https://img.shields.io/curseforge/v/614378?style=for-the-badge&logo=curseforge)](https://curseforge.com/wow/addons/actionbar-buddy-elvui-plugin) [![GitHub tag (with filter)](https://img.shields.io/github/v/tag/Repooc/ElvUI_ActionBarBuddy?logo=github&label=Version&style=for-the-badge)](https://github.com/Repooc/ElvUI_ActionBarBuddy/tags)

**Choose when your action bars appear.** ActionBar Buddy expands on ElvUI's fading options with shared display triggers and individual settings for each bar. Keep your bars visible when you need them and fade them when you don't.

Requires **ElvUI** with its **ActionBars** module enabled. Supports official WoW versions supported by ElvUI, including Retail, Classic variants, Wrath (Titan Reforged), and Forever. Available options vary by client.

## Features

- **Shared or custom triggers:** Use one set of Global display triggers across your bars, or enable Custom Triggers for individual bars.
- **Numbered, pet, and stance bars:** Configure fading for ElvUI's action bars, pet bar, and stance bar.
- **Flexible display conditions:** Choose from combat, mouseover, casting, target/focus, health, taxi, vehicle, possession, location, and spellbook/talent conditions where available.
- **Grouped mouseover:** Hovering a participating bar, button, or spell flyout reveals other participating bars with Mouseover enabled.
- **Separate shown and faded opacity:** Set Global Fade Transparency for inactive bars. Enable Use Bar Alpha to use a bar's ElvUI Alpha setting when a trigger is active.
- **Retail skyriding controls:** Choose which bars appear while skyriding. Remove Skyriding Override lets Bar 1 keep its normal paging instead of automatically switching to the skyriding action page.

## Getting started

1. Open ElvUI's options with `/ec`.
2. Go to **Repooc Reforged Plugins > ActionBar Buddy > Bar Settings**.
3. Turn on **Enable ActionBar Buddy Fading** for each bar you want the plugin to control.
4. Leave **Custom Triggers** disabled to use the shared settings under **Global > Display Triggers**.
5. Choose your Global triggers and adjust **Global Fade Transparency**. A value of **0%** is fully opaque; **100%** is fully transparent.
6. For a bar that needs different conditions, enable **Custom Triggers** and configure its **Custom Display Triggers**.

Any active display trigger reveals a bar. When none are active, Global Fade Transparency applies, including on bars with Custom Triggers enabled. ElvUI's bar visibility conditions still apply.

While ActionBar Buddy fading is enabled for a bar, the plugin controls its fading. ElvUI's own Mouseover and Inherit Global Fade settings resume when you disable the plugin's fading for that bar.

### Give Bar 1 its own skyriding trigger

Enable ActionBar Buddy fading on the bars you want to manage. Disable **Skyriding** in the Global triggers, then enable **Custom Triggers** and **Skyriding** for Bar 1. Other enabled conditions, such as combat or mouseover, can still reveal the remaining bars.

### Location and spellbook modifiers

- **Instance:** Select the locations where the trigger applies. With no location modifiers selected, it applies inside supported instances. Select **Open World** to include areas outside instances.
- **Player Spells Open:** On clients with the modern player-spells window, select spellbook, specialization, or talent panels. With no panel modifiers selected, any of those panels qualifies.
- **Combat and Taxi:** Cycle through the three choices to show bars in that state, outside that state, or ignore the condition.

## Support and feedback

Found an issue or have a suggestion? Include your WoW version, ElvUI version, ActionBar Buddy version, and the steps needed to reproduce the issue. Lua errors and screenshots are helpful too.

- [Discord](https://repoocreforged.dev/discord)
- [Issue tracker](https://github.com/Repooc/ElvUI_ActionBarBuddy/issues)
- [Wago](https://addons.wago.io/addons/actionbar-buddy-elvui-plugin)
- [CurseForge](https://www.curseforge.com/wow/addons/actionbar-buddy-elvui-plugin)

[![GitHub Sponsors](https://img.shields.io/github/sponsors/Repooc?style=for-the-badge&logo=github)](https://github.com/sponsors/Repooc) [![Patreon](https://img.shields.io/endpoint.svg?url=https%3A%2F%2Fshieldsio-patreon.vercel.app%2Fapi%3Fusername%3Drepoocreforged%26type%3Dpatrons&style=for-the-badge)](https://patreon.com/repoocreforged) [![ko-fi](https://img.shields.io/badge/_-KO--FI-red?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/repoocreforged)

## Translations

Every language file in `ElvUI_ActionBarBuddy/Locales` lists the same plugin-specific keys. To translate, replace `true` with a quoted translation, for example `L["Custom Triggers"] = "Your translation"`. For `ABB_CREDITS`, translate the English value. Keep the keys, format placeholders such as `%s`, and color codes unchanged. Untranslated entries display English.

Shared labels already translated by ElvUI are listed as comments at the end of each file. Leave those commented out so the plugin preserves ElvUI's translations. `enUS` also covers `enGB`; `esES` and `esMX` have separate files.

## Screenshots

![ActionBar Buddy configuration overview](https://cdn-images.repoocreforged.dev/ActionBarBuddy/Config1.png)
![ActionBar Buddy bar settings](https://cdn-images.repoocreforged.dev/ActionBarBuddy/Config2.png)
