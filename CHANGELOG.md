# Changelog

## 1.3.0

### New

- **Low HP warning** (Warnings tab, off by default), like the low MP one: a chat/sound warning when
  your automaton's HP falls to the % you set, once per drop, with the HP bar flashing while it is
  low and a white line marking the level. Adjustable: the level, how far the HP must recover
  before it warns again, and its own chat message, sound and flash switches. The MP warning got
  the same adjustable gap and switches, plus the white level line on the MP bar. If the Repair
  reminder fires at the same moment, only that line is said.
- **Automaton Oil count at all times** (Automaton tab → Show my Automaton Oil, off by default): the
  count ("Oil+1 x5 (+12 more)") on the HP bar or on a line of its own, whether or not Repair is
  cooling down. Orange at or below a level you set (5 by default), red when no oil is equipped.
- **Hide the text on the HP, MP and TP bars** (Automaton tab → Text on these bars): the full name
  ("Automaton HP", the default, which already shortens itself to "HP" in a narrow window), always
  the short "HP / MP / TP", or none, which leaves just the number. The oil count, the buff icons
  and the target bar work with it.
- **The settings window has its own colours** (Look tab → Colours → Settings window colours). It is
  a dark blue by default whatever your Ashita theme is, or "Match my Ashita theme" to use yours.
  Only this window is changed: the colours are applied just before it is drawn and removed right
  after, so Ashita's theme, the timers window and other addons are untouched. A profile does not
  change this choice.
- **Author name** is now Viorra: shown by Ashita's addon list, in `/pupt status` and at the bottom of the Help tab.
- **A tidier settings window.** Seven tabs (General, Automaton, Maneuvers, Warnings, Look, Profiles,
  Help) with collapsible sections instead of nine tabs and one very long Automaton tab. All warnings
  and how you are told about them are now on one **Warnings** tab. Alerts, Appearance, Recasts and
  Overload moved: Alerts to Warnings, Appearance to Look, Recasts and Overload into Maneuvers.
  Every setting is still there and no setting changed its meaning or default.

## 1.2.0

### New

- **Automaton ability icons** (Automaton tab → How abilities are shown). Each ability your
  automaton's setup gives it is an icon with the icon and colour of the maneuver that powers it
  (Fire, Light, Wind, Earth, Dark; a grey shield for Shield Bash). Used: the icon greys out and
  refills as it recharges, with its time under it. Ready: filled in again. Ready but without its
  maneuver: dim with an orange dot, which replaces the old "Needs Earth" text. Options: icons only
  (the default), icons while ready with bars while cooling down, or bars as before; icon size, names,
  time under or instead of the name, and a dot per maneuver of its element that is up. Icons wrap
  in narrow windows. Turning an ability off (On box) stops tracking it.
- Mana Converter and Economizer (both Dark) now use the Dark colour like every other ability uses
  its element's. Colours still at the old blue and magenta defaults change by themselves; colours you
  picked stay.
- **Low MP warning** (Automaton tab, off by default): a chat/sound warning when your automaton's MP
  falls to the % you set, once per drop, with the MP bar flashing while it is low.
- **Automaton buffs** (Automaton tab → Automaton buffs). The effects on your automaton (Protect,
  Shell, Haste, Regen, debuffs with a red frame ...), followed from the game's battle messages.
  Choose how: icons under the bars (default), small icons on the HP bar, named pills, small icons
  left of the bars, or not shown. Optional estimated times for the usual spells. Effects already on
  the automaton before PupTimers loaded or before a zone are not known until cast again. This adds
  a read of incoming battle messages (0x029) and of the target list of nearby action packets (0x028),
  only while your automaton is out; it is on by default, and "Not shown" turns it off.
- **Automaton TP bar** (Automaton tab, off by default). Shows your automaton's TP from 0 to 3000,
  with a line at 1000 where its weapon skills become possible. It is read from the game client
  like the HP and MP bars, and only while the option is on.
- **Automaton target bar** (Automaton tab, off by default): the name and HP % of the monster your
  automaton is fighting, above or below its HP/MP/TP bars, hidden or dim when it has no target, and
  orange when a player outside your party has claimed the monster. It is set when you use Deploy on
  a monster and follows the target of the automaton's own actions; Retrieve clears it. Both are
  action packets PupTimers already read for ability detection. The monster's name, HP % and claim
  come from the game client's entity list: no new packet reads.
- **Text size** (Appearance tab, 0.6x to 2.5x) makes the text on the bars larger or smaller
  without changing the overall size. Bars grow to fit larger text.
- **Text padding** (Appearance tab, 0 to 16) sets the gap between a bar's edge and its text.
  "Bar spacing" is still the gap between bars.

PupTimers still only reads what the game client already has: it never sends, changes or blocks a
packet, only keeps its own `/pupt` command from reaching the game, and never acts for you.

## 1.1.1

A review of safety, resource use, bugs and ease of use. PupTimers still only reads what the game
client already has: it never sends, changes or blocks a packet, only keeps its own `/pupt` command
from reaching the game, and never acts for you.

### Fixed

- The sample bars of an unlocked, idle window now show only while the settings window is open, so
  they no longer appear every time you Deactivate your automaton.
- Automaton buffs and ability icons now disappear as soon as the automaton does, not a few seconds
  later.

- A job ability's "is ready" alert was lost when its recast ended during a loading screen.
- Turning off "Show maneuvers" also hid the overload bars, the OVERLOADED countdown and the
  Unpowered line; they now follow their own options.
- "X is ready!" was announced for an ability turned off while its bar was running.
- The Repair reminder ignores an automaton at 0% HP.
- On Ashita 4.3, the game clock was not found and buff end times used the PC clock instead.

### Easier to use

- The first-run sample bars are headed "Sample bars (/pupt lock)", the first-run hint says so, and
  it is shown again for each character you log in with.
- `/pupt lock`, `unlock`, `show`, `hide` and `toggle` say what happened. `/pupt unlock` on another
  job opens the settings window, where the timer window can be placed. `/pupt status` shows whether
  the window is shown and locked.
- Commands with a missing name show how to use them. `/pupt pet` and `/pupt player` alone show the
  current name instead of clearing it. `/pupt start` says when the ability is turned off, and
  `/pupt test` says when the timer window is hidden.
- Profile names work in any capitals: loading, deleting, and saving over a profile (saving "tank"
  updates "Tank" instead of adding a second profile).
- Narrow windows keep their meaning: the Repair bar keeps the oil ("Repair (Oil+1 x6)"), the
  Unpowered line names the missing maneuvers ("Needs Fire, Light") and the Deactivate hint reads
  "Deactivating resets Activate".
- The maneuver recast bar is labelled "Next maneuver".
- Restoring the default cooldowns and colours, restoring the overload defaults, resetting the
  overload estimate and choosing a colour scheme ask for a second click, like "Reset all settings",
  deleting a profile and copying settings already did.
- The Flame Holder and Ice Maker notes are shown once per session.
- The maneuver duration is a typed number (a stray click on a slider could change it). Numbers
  typed in the settings window are stored when you press Enter or click elsewhere, so a half-typed
  value (the "6" of "65") never reaches the timers. "Extra threshold" and "Extra decay" moved under
  "Show server constants", and "Restore overload defaults" also resets them and the two Heatsink
  cooling options.
- Clearer wording: "Read the game's combat data", the Alerts tab says it covers every alert, the
  Automaton tab warns when chat reading is off (abilities you add need it), and "colour" is spelt
  the same everywhere.

### Lighter and safer

- Closing the settings window writes the settings only when something changed.
- The settings window no longer rebuilds its fixed tables every frame.
- An error inside a `/pupt` command is reported in one plain line, like errors elsewhere.
- Code cleanup with no change in behaviour: the game reading is split into named steps, repeated
  code is shared, and unused code and fields are gone.

## 1.1.0

### New

- **Your automaton's setup, read from the game:** frame, head, all 12 attachments, exact HP/MP and
  stats, from the data the game client already receives for the automaton menus (packet 0x044).
  `/pupt status` lists the setup.
- **Attachment-aware abilities:**
  - The Automaton tab lists only the abilities your setup can use ("Show every ability" lists the
    rest).
  - A dim "Unpowered: Provoke (Fire)" line names equipped abilities whose maneuver is not up, with
    an optional alert (off by default).
  - READY bars say what they need, e.g. "needs Fire".
  - Chat explains maneuvers an attachment used up, which the game does not show: Economizer,
    Replicator, Eraser, Flame Holder, Ice Maker, Condenser and Schurzen.
  - The Unpowered line, its alert and the chat notes each have an option on the Maneuvers tab.
- **Heatsink** is taken from the setup for the overload estimate.
- **Burden per maneuver from stats:** PupTimers works out what each maneuver should add from your
  stats and your automaton's. It uses that only after it has matched the game's own reports twice,
  and only while your gear and buffs have not changed since the game last sent your stats (gear
  swapped in right before a maneuver counts too). Otherwise it learns the value from the game's
  reports, as before.
- **Automaton HP and MP bars** (optional), with marks for where Economizer, Mana Converter and
  Replicator fire while their maneuvers are up.
- **Repair helper:**
  - The Repair bar shows the oil in your ammo slot and how many more you carry, e.g.
    "Repair (Oil+1 x5, 12 more)".
  - You are told when Repair is ready but no oil is equipped, and when Repair uses the last oil of
    the equipped stack (taking the oil off is not running out).
  - An optional reminder fires when automaton HP falls to a % you choose while Repair is ready.
- **Deactivate hint** when the automaton is at exactly full HP while Activate is cooling down.
- **Maneuver timers: Auto / Game / Flat.**
  - Auto counts 60 seconds from each maneuver.
  - If a maneuver ever lasts longer, Auto says so once and follows the game's buff timers from then
    on.
- **Profiles:**
  - Save, load and delete named profiles; they are shared by all your characters.
  - Choose a profile for each automaton frame and tick "Load the profile chosen below when the
    automaton's frame changes" to switch with the frame.
  - Copy another character's settings with `/pupt copyfrom <character>`.
  - The window position, lock, the way new bars grow and names stay with each character.
  - The profiles file and other characters' settings files are read by PupTimers' own parser, which
    only understands plain data: nothing in them is ever run.
- **Colours:**
  - Every colour can be changed, including the overload risk colours.
  - Colour-blind friendly and High contrast schemes.
- **Layout:**
  - New bars can grow up (for a window above the chat log) or down.
  - The window can hide during cutscenes.
  - Narrow windows use short names.
- **Reset:** a "Reset all settings" button and `/pupt defaults`.
- **`/pupt status`** shows the version, the maneuver timer mode, where the burden numbers come from,
  your automaton's setup and the last error.
- README section "What PupTimers reads, and what it never does", for approval reviewers.
- MIT licence and this changelog.

### Changed

- **Current server rules.** PupTimers now uses LandSandBoat's Puppetmaster rules for this era as of
  mid-2026. HorizonXI moved to LandSandBoat code in January 2026, before these rules were added
  there; its wiki has since been updated "to match server data" with some of the same values (such
  as Reactive Shield's 60 seconds), but the rest is not confirmed for HorizonXI. The burden each
  maneuver adds is only used once the game's own overload reports confirm it, and the other values
  can be changed in the settings:
  - an automaton starts at 35 burden (was 30);
  - a maneuver adds 14 to 20 burden depending on stats;
  - a Dark Maneuver adds 8 with a Valoredge or Sharpshot frame, 14 with the others;
  - Heatsink adds +1 cooling per tick (adjustable; the older "more with each Water Maneuver" rule
    can be switched on);
  - Reactive Shield's cooldown is 60 seconds (was 65).

  Settings still at the old defaults are updated automatically; values you changed yourself are
  kept.
- The Tactical Processor checkbox was removed. No server code PupTimers knows of changes the
  overload threshold for it: this era's code gives it −5, but on the automaton, and the overload
  check only reads your own threshold.
- Kenkonken also divides the burden a new automaton starts with by 3, as the server does.
- Abilities ticked "On act." also start when the server re-creates the automaton after a zone, as
  newer server code puts them on cooldown then too.
- Disruptor, Regulator, Heat Capacitor and Barrage Turbine cannot be obtained on HorizonXI, so they
  are hidden unless you choose "Show every ability".
- Barrier Module was removed.
- Overload numbers that are PupTimers' estimate are marked with "~".
- Problems are reported in one plain line, at most once a minute.
  - If reading action data or chat keeps failing, that part turns itself off and the rest keeps
    working.
  - `/pupt status` shows the last problem.
- Deploy and Retrieve bars use a 10-second recast.

### Fixed

- Turning off the overload estimate left its risk warning on.
- A line typed in chat, such as `/em uses Fire Maneuver.`, could count as a maneuver. Say, shout,
  tell, party, linkshell, emote and other conversation lines are now never read as actions.
- PupTimers kept reading game memory on other jobs. On other jobs it now only checks your job (to
  notice when you are back on Puppetmaster) and tracks nothing.
- "The timer window is unlocked" was printed at every game start, even when your window was locked.
  It now appears only the first time you are on Puppetmaster with the window unlocked.
- An error could repeat every 10 seconds for as long as it lasted.

## 1.0.0

First release:

- automaton ability cooldowns;
- maneuver icons with the shared maneuver recast;
- a per-element overload estimate;
- Puppetmaster job ability recasts;
- the `/pupt` settings window;
- support for Ashita 4.16 and 4.3.
