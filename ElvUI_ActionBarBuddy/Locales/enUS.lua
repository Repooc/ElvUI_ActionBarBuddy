-- English localization for enUS and enGB.
local L = ElvUI[1].Libs.ACL:NewLocale('ElvUI', 'enUS', true, true)

-- Plugin strings only; shared labels use ElvUI translations.
-- Replace true with a translated string. Keep every key unchanged.
-- Preserve format placeholders (such as %s), color codes, and |r in translations.
-- ABB_CREDITS uses an English value because its key is not display text.

L["%sElvUI|r %s Settings"] = true
L["ABB_CREDITS"] = "Thank you to everyone who helps maintain this addon through testing, coding, artwork, and donations. Donors are listed by request, using the name provided in their message or donation note."
L["Addons on CurseForge"] = true
L["Addons on Wago"] = true
L["Bar %s"] = true
L["Bar Alpha"] = true
L["Coding"] = true
L["Combat (|cff%s%s|r)"] = true
L["Community"] = true
L["CurseForge Page"] = true
L["Custom Display Triggers"] = true
L["Custom Triggers"] = true
L["Development Version Testers"] = true
L["Display Triggers"] = true
L["Donors"] = true
L["Enable ActionBar Buddy Fading"] = true
L["Enable ActionBar Buddy fading under Bar Settings for each bar you want to control. These display triggers are shared by bars without Custom Triggers enabled. Any active trigger reveals a bar; otherwise, Global Fade Transparency applies. ElvUI's bar visibility conditions still apply."] = true
L["Has Focus"] = true
L["Has Override Bar"] = true
L["Has Target"] = true
L["Hide As Passenger"] = true
L["Hovering any bar with ActionBar Buddy fading and Mouseover enabled reveals other bars with both enabled. Buttons and spell flyouts also count as mouseover."] = true
L["Ignore Combat"] = true
L["Ignore Taxi"] = true
L["In Dungeon"] = true
L["In PvP"] = true
L["In Raid"] = true
L["In Scenario"] = true
L["In Vehicle"] = true
L["Keep Bar 1 on its normal action page while skyriding. Vehicle, possess, shapeshift, and manual paging keep ElvUI's default priority."] = true
L["Let ActionBar Buddy control this bar's fading. Use the Global display triggers unless Custom Triggers is enabled. ElvUI's Mouseover and Inherit Global Fade settings resume when this option is disabled. ElvUI's bar visibility conditions still apply."] = true
L["Link to the latest development version."] = true
L["Modifiers"] = true
L["No donors to display yet."] = true
L["Not Max Health"] = true
L["Not On Taxi"] = true
L["On Taxi"] = true
L["Open World"] = true
L["Player Casting"] = true
L["Player Spells Open"] = true
L["Profession Book Open"] = true
L["Remove Skyriding Override"] = true
L["Select Defaults"] = true
L["Select None"] = true
L["Show in the selected location types. With no location modifiers selected, show in instances rather than the open world."] = true
L["Show while a selected spellbook, specialization, or talent panel is open. If no panel modifiers are selected, any of these panels qualifies."] = true
L["Skyriding"] = true
L["Specialization Panel Open"] = true
L["Spellbook Open"] = true
L["Support"] = true
L["Supporters"] = true
L["Talent Panel Open"] = true
L["Taxi (|cff%s%s|r)"] = true
L["Transparency when none of a bar's selected display triggers are active: 0% is fully opaque and 100% is fully transparent. Applies to every bar with ActionBar Buddy fading enabled, including bars using Custom Triggers."] = true
L["Use Bar Alpha"] = true
L["Use the Custom Display Triggers below for this bar instead of the Global display triggers. Global Fade Transparency still applies."] = true
L["Wago Page"] = true
L["When a display trigger is active, use this bar's Alpha setting from ElvUI. When disabled, active triggers use full opacity. When no display trigger is active, Global Fade Transparency applies."] = true
L["You Possess Target"] = true

-- Shared keys supplied by ElvUI; do not redefine them here.
-- L["Bar Settings"]
-- L["Credits"]
-- L["Development Version"]
-- L["Discord"]
-- L["Download"]
-- L["Global"]
-- L["Global Fade Transparency"]
-- L["Help"]
-- L["In Combat"]
-- L["Instance"]
-- L["Mouseover"]
-- L["Out of Combat"]
-- L["Pet Bar"]
-- L["Plugins"]
-- L["Select All"]
-- L["Stance Bar"]
-- L["Ticket Tracker"]
