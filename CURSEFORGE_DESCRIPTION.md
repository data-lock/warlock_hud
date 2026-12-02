# Warlock HUD

**Your Warlock. Your HUD. Your raid, organized.**

Warlock HUD is a customizable combat HUD and utility toolkit built specifically for **World of Warcraft: Forever**.

Track DoTs across multiple enemies, manage cooldowns, buffs, consumables, and Soul Shards, coordinate Warlock assignments, handle summon requests, and now **check your raid readiness before the pull**.

It started as a personal addon and has grown through suggestions, testing, and feedback from fellow Warlocks.

**Less time managing your UI. More time playing your Warlock.**

![Warlock HUD in action](https://raw.githubusercontent.com/data-lock/warlock_hud/main/screenshots/whud-ui-1-slim.jpg)

---

## New in v1.2.0 — Ready Check!

**Raids are starting. Let's make sure you're prepared.**

Warlock HUD now includes a configurable **Ready Check** companion that works alongside Blizzard's ready-check system.

When a ready check starts, Warlock HUD can open a separate window showing whether your character has the buffs, consumables, and Warlock essentials you've configured as required.

### Check your preparation

**Consumables**
- Well Fed
- Flask effects
- Individual elixirs
- Weapon coatings, including Wizard Oil, Firestone, and Spellstone

**Buffs**
- Demon Armor / Demon Skin
- Arcane Intellect
- Power Word: Fortitude
- Mark of the Wild
- Divine Spirit
- Blessings and other supported group buffs

**Warlock essentials**
- Soul Shard reserves
- Active demon or Demonic Sacrifice effects
- Pet health
- Healthstone availability
- Assigned Soulstone status
- Fishing rod equipment checks

### Know what needs attention

Each check has a clear status:

- **Ready** — Your requirement is satisfied.
- **Missing** — Something you need isn't active or available.
- **Expiring** — A buff or consumable is running low on time.
- **Unknown** — The game doesn't provide enough information to verify it.
- **Optional / Not Available** — Informational or not applicable to your current situation.

Active buffs and consumables show their recognized names and remaining durations where available.

### Make it your own

Not every Warlock needs the same preparation.

Choose which checks are required, configure group-buff applicability, set your expiring-soon threshold, and decide which checks appear in the window.

You can also open a local preview to test the layout and configuration without starting a real ready check.

Open settings with **`/whud`** and select **Ready Check** under the Warlock HUD options.

Ready Check does **not** automatically answer Blizzard's Ready or Not Ready prompt. It provides information so you can make that decision yourself.

---

## Get Started

Choose a starting preset in the welcome screen:

- **Basic** — The core HUD: DoTs, buffs, procs, cooldowns, consumables, and Soul Shards.
- **Advanced** — Adds Multi-Target DoTs, predicted damage, threat indicators, and summon tools.

These are just starting points. Every feature remains configurable afterward, and your other profiles and saved Edit Mode positions are preserved when applying a preset.

Open settings with **`/whud`** or **`/whub`**.

![Getting Started](https://raw.githubusercontent.com/data-lock/warlock_hud/main/screenshots/whud_options_0_welcome.png)

---

## Multi-Target DoTs

**Spread the DoTs. Keep track of the chaos.**

Track up to **16 enemies** in a customizable window:

- Monitor Corruption, Immolate, Siphon Life, Banes, and Demonic Brand.
- See native DoT countdowns and stacks where available.
- Track enemy health, portraits, raid markers, and optional 20% / 35% health markers.
- See estimated remaining DoT damage and a visual warning when it may be enough to kill your target.
- Monitor personal threat with LOW, MED, and HIGH indicators when available.
- Keep last-seen enemies visible with their estimated remaining DoT damage.
- Customize window scale, transparency, size, layout, and icon visibility.

![Multi-Target DoTs](https://raw.githubusercontent.com/data-lock/warlock_hud/main/screenshots/warlock_hud_mtd.gif)

Damage predictions are estimates, not guaranteed kills. Forever restricts some combat information, which can affect target discovery and calculations.

The Multi-Target window is view-only. Target enemies normally through the game world, nameplates, or Tab.

---

## Combat HUD

Keep the information you need visible without opening additional panels.

### Spells, cooldowns, and procs

- Track Corruption, Immolate, Siphon Life, Banes, Curses, Drains, and Demonic Brand.
- Monitor Warlock, racial, and pet cooldowns.
- Track Nightfall, Power Infusion, Soul Harvest, and other supported procs.
- Customize icon ordering, sizes, colors, and visibility.
- Show abilities only while they're on cooldown if you prefer a cleaner HUD.
- Display channel tick markers for Drain spells, Rain of Fire, and Wrack.
- Optionally warn when casting lower-rank spells.

### Buffs and consumables

- Track Demon Armor, Soul Link, Demonic Sacrifice effects, and group buffs.
- Monitor Well Fed, flasks, elixirs, weapon oils, Firestones, Spellstones, and mana-regeneration effects.
- Configure missing-buff and missing-consumable reminders.
- Use Blizzard-native countdowns where supported.

### Demons and Soul Shards

- Get reminders when your demon is missing.
- Enable pet-health warnings at 35% health or below.
- Track known and missing grimoires at demon trainers.
- Monitor Soul Shards with configurable reserves, low-count alerts, and overflow warnings.
- Manually delete eligible excess shards while respecting your configured minimum.

![Warlock HUD bars](https://raw.githubusercontent.com/data-lock/warlock_hud/main/screenshots/whud-ui-2-demo-all.jpg)

---

## Raid Assignments

**Coordinate your Warlocks without juggling spreadsheets or raid chat.**

Assign and synchronize responsibilities for:

- **Curses and Banes** — Decide which Warlock handles each effect.
- **Fear and Banish** — Coordinate control assignments using raid markers.
- **Soulstones** — Assign recipients and track responsibilities.

Assignments can synchronize between Warlock HUD users, be announced to the group, and integrate with the HUD to highlight casts that don't match your assignment.

---

## Summon Request Queue

**No more hunting through raid chat for "123"!**

Warlock HUD collects summon requests from party, raid, instance chat, and eligible group-member whispers.

The separate summon window includes:

- A queue of players waiting for summons.
- Waiting timers and pending-summon indicators.
- Secure summon buttons.
- Optional automatic removal when players arrive nearby.
- Configurable keywords, request sources, and announcements.

The queue can be moved, resized, and scaled independently.

Summoning still requires player interaction.

![Summon Request Queue](https://raw.githubusercontent.com/data-lock/warlock_hud/main/screenshots/whud_summon_window.png)

---

## Healthstones and Soulstones

Keep track of the stones your raid depends on.

- Track completed Healthstone trades and review who you've supplied.
- Optionally place a Healthstone into an eligible empty trade. You still accept the trade yourself.
- Track assigned Soulstone recipients and available status information.
- Enable a flashing reminder when your Soulstone is ready and available again.
- Receive configurable notifications for supported stone-related events.

Healthstone distribution records completed trades; they can't confirm whether another player still has the stone.

---

## Make It Yours

**Your HUD should work the way you play.**

- Move, resize, reorder, and customize HUD elements.
- Choose which spells, cooldowns, buffs, procs, and consumables to track.
- Customize fonts, icon sizes, colors, reminders, and visibility.
- Hide rows you don't need, including outside combat.
- Scale the Multi-Target, Summon, and Assignment windows independently.
- Create profiles for different playstyles and specializations.
- Switch profiles with dual spec.
- Export and import settings to share your configuration with other Warlocks.

Use **Edit Mode** and the built-in HUD demo to arrange everything before combat.

![Warlock HUD Settings](https://raw.githubusercontent.com/data-lock/warlock_hud/main/screenshots/whud_options_3_rows_and_layouts.png)

---

## Built for WoW: Forever

Warlock HUD is developed specifically for **World of Warcraft: Forever (1.60.1)**.

It uses Blizzard-native aura and cooldown rendering wherever possible and respects Forever's protected combat API restrictions.

Some information may be unavailable or estimated during combat. Where the client cannot safely verify something, Warlock HUD aims to distinguish unknown information from a confirmed missing effect.

---

## Feedback & Community

Warlock HUD started as a personal project, and many of its features have come directly from player suggestions.

Have an idea, found a bug, or want to suggest something for the next update?

Leave a comment here on CurseForge or [open an issue on GitHub](https://github.com/data-lock/warlock_hud/issues).

Warlock HUD is open source under the **Apache 2.0 license**.

[View the source code and releases on GitHub](https://github.com/data-lock/warlock_hud)

### Thank You!

A huge thank you to my guildmates in **East End Trading Co [EU]** for helping test and improve Warlock HUD, especially **Tiny** and **Wheat**.

Thanks also to **stevegeoffmcgeofforington**, **GamaKatsu**, **Drugnanov**, **devast**, and everyone who has shared suggestions, bug reports, and testing along the way.

Special acknowledgement to the developer of [DoesItDie](https://www.curseforge.com/wow/addons/does-it-die), whose work with Forever's protected health values helped inspire Warlock HUD's lethal DoT indicator.

**See you in Forever! 💜**
