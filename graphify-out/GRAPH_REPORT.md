# Graph Report - thiên nghịch  (2026-12-22)

## Corpus Check
- 194 files · ~105,642 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1932 nodes · 4649 edges · 93 communities (71 shown, 22 thin omitted)
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 368 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- hero/entry.gd / hero/awakening.gd [0]
- gear/canopy.gd / hero/check_story.gd [1]
- hud.gd / hero/atlas.gd [2]
- actors.gd / hero/cultivation_panel.gd [3]
- hero/van_tri.gd / hero/test_van_tri.gd [4]
- hero/quy_battle.gd / hero/emissary.gd [5]
- shock/spirit_fx.gd / shock/sunder_fx.gd [6]
- gear/treasury.gd / codex_rules.gd [7]
- online/client/battle.gd / online/server/raid.gd [8]
- hero/linh_thu.gd / shock/shatter.gd [9]
- gear/inventory.gd / gear/tiles.gd [10]
- game.gd / hero/cultivation.gd [11]
- hamlet/garden.gd / hamlet/architecture.gd [12]
- src/stage/journey.gd / data/aurora.json [13]
- hamlet/outlands.gd / hamlet/bamboo_grove.gd [14]
- hero/estate.gd / hero/check_initiation.gd [15]
- zones.gd / hamlet/layout.gd [16]
- hero/cultivation.gd / data/cultivation.json [17]
- hamlet/vault.gd / hamlet/arena_art.gd [18]
- addons/effekseer/src/EffekseerEffectInspector.gd / addons/effekseer/src/EffekseerEffectInspectorPlugin.gd [19]
- hamlet/builder.gd / hamlet/water.gdshader [20]
- shock/tempest.gd / shock/ward.gdshader [21]
- src/stage/loadout.gd / data/canopy.json [22]
- hero/relic_art.gd / hero/relics.gd [23]
- gear/draw_relics.cjs [24]
- hero/main_story.gd [25]
- hamlet/vankhe.gd [26]
- hero/console.gd [27]
- gear/progress.gd / src/stage/loadout.gd [28]
- hero/quang_duc.gd / hero/path_arts.gd [29]
- addons/effekseer/src/EffekseerSound.gd / hero/kitten.gd [30]
- hero/pilgrimage.gd [31]
- game.gd / âm.gd [32]
- game.gd / hero/divine.gd [33]
- src/stage/loadout.gd / gear/progress.gd [34]
- src/stage/journal.gd / src/stage/loadout.gd [35]
- hero/season.gd / game.gd [36]
- sky.gd / hamlet/wildflowers.gd [37]
- services/economy/src/rules.ts [38]
- game.gd / hero/motion.gd [39]
- hero/village_law.gd / game.gd [40]
- world.gd / hamlet/scenery.gd [41]
- gear/field_loot.gd / game.gd [42]
- src/stage/loadout.gd / src/stage/journal.gd [43]
- hamlet/transit.gd / hamlet/portal.gdshader [44]
- addons/effekseer/plugin.gd [45]
- addons/effekseer/src/EffekseerEditorMenu.gd [46]
- addons/effekseer/src/EffekseerEffectImportPlugin.gd [47]
- addons/effekseer/src/EffekseerResourceImportPlugin.gd [48]
- src/stage/loadout.gd / gear/progress.gd [49]
- hero/check_hunt.gd / gear/realm_power.gd [50]
- src/stage/loot_service.gd / data/chests.json [51]
- services/economy/src/store.ts [52]
- src/stage/companion.gd / data/party.json [53]
- hero/titles.gd [54]
- game.gd / hero/estate.gd [55]
- hero/companion.gd [56]
- services/economy/src/story.ts [57]
- shock/quy_fx.gd [58]
- hero/test_beasts.gd / TEST Linh Thu.cmd [59]
- services/economy/src/party.ts [60]
- tests/online/balance.mjs [61]
- hamlet/forage.gd / hamlet/vankhe.gd [62]
- hero/check_console.gd [63]
- hero/check_expansion.gd [64]
- hero/contributions.gd [65]
- shock/electric.gd [66]
- hero/test_trial.gd / TEST Do Kiep.cmd [67]
- hero/test_market.gd / TEST Kho Do.cmd [68]
- hero/test_judgment.gd / TEST Tram Hon.cmd [69]
- addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd [70]
- hero/check_cultivation.gd [71]
- hero/check_market.gd [72]
- hero/test_xich_uyen.gd [73]
- hamlet/fracture.gd [74]
- hero/test_cultivation.gd [75]
- pet_bench.gd [76]
- tests/online/run.gd [77]
- hero/check_arena_scenery.gd [78]
- services/economy/src/gateway.ts [79]
- tests/online/network.mjs [80]

## God Nodes (most connected - your core abstractions)
1. `game.gd::_process` - 34 edges
2. `game.gd::_input` - 33 edges
3. `game.gd::cast` - 28 edges
4. `game.gd::change_zone` - 27 edges
5. `game.gd::defeat` - 27 edges
6. `game.gd::say` - 26 edges
7. `hero/van_tri.gd::poly` - 26 edges
8. `hero/van_tri.gd::line` - 24 edges
9. `game.gd::save_state` - 23 edges
10. `game.gd::strike` - 23 edges

## Surprising Connections (you probably didn't know these)
- `game.gd::save_state` --calls--> `hero/cultivation.gd::serialize`  [INFERRED]
  game.gd → hero/cultivation.gd
- `game.gd::save_state` --calls--> `hero/estate.gd::record`  [INFERRED]
  game.gd → hero/estate.gd
- `game.gd::save_state` --calls--> `hero/linh_thu.gd::save`  [INFERRED]
  game.gd → hero/linh_thu.gd
- `game.gd::save_state` --calls--> `hero/pilgrimage.gd::record`  [INFERRED]
  game.gd → hero/pilgrimage.gd
- `game.gd::save_state` --calls--> `hero/season.gd::record`  [INFERRED]
  game.gd → hero/season.gd

## Import Cycles
- None detected.

## Communities (93 total, 22 thin omitted)

### Community 0 - "hero/entry.gd / hero/awakening.gd [0]"
Cohesion: 0.06
Nodes (70): hero/awakening.gd::_init, hero/awakening.gd::draw_front, hero/awakening.gd::draw_overlay, hero/awakening.gd::draw_scenery, hero/awakening.gd::finish, hero/awakening.gd::halo, hero/awakening.gd::handle, hero/awakening.gd::lotus (+62 more)

### Community 1 - "gear/canopy.gd / hero/check_story.gd [1]"
Cohesion: 0.06
Nodes (63): gear/canopy.gd::background, gear/canopy.gd::card, gear/canopy.gd::details, gear/canopy.gd::draw, gear/canopy.gd::glyph, gear/canopy.gd::icon, gear/canopy.gd::level, gear/canopy.gd::name_of (+55 more)

### Community 2 - "hud.gd / hero/atlas.gd [2]"
Cohesion: 0.08
Nodes (66): hero/atlas.gd::build, hero/atlas.gd::captions, hero/atlas.gd::compass, hero/atlas.gd::district, hero/atlas.gd::draw, hero/atlas.gd::heading, hero/atlas.gd::local, hero/atlas.gd::profile (+58 more)

### Community 3 - "actors.gd / hero/cultivation_panel.gd [3]"
Cohesion: 0.06
Nodes (54): actors.gd::_draw, actors.gd::beast_pose_key, actors.gd::beast_rig, actors.gd::disc, actors.gd::draw_beast_aura, actors.gd::flap_wing, actors.gd::human, actors.gd::ln (+46 more)

### Community 4 - "hero/van_tri.gd / hero/test_van_tri.gd [4]"
Cohesion: 0.12
Nodes (59): hero/test_van_tri.gd::_initialize, hero/test_van_tri.gd::cards, hero/test_van_tri.gd::demo, hero/test_van_tri.gd::keys, hero/test_van_tri.gd::show_gallery, hero/van_tri.gd::_draw, hero/van_tri.gd::apply_spine, hero/van_tri.gd::axial_boot (+51 more)

### Community 5 - "hero/quy_battle.gd / hero/emissary.gd [5]"
Cohesion: 0.07
Nodes (54): foe_rules.gd::apply, foe_rules.gd::armor_damage, foe_rules.gd::id_for, foe_rules.gd::inside_circle, foe_rules.gd::inside_lane, foe_rules.gd::next_enabled, foe_rules.gd::recover_armor, foe_rules.gd::refresh (+46 more)

### Community 6 - "shock/spirit_fx.gd / shock/sunder_fx.gd [6]"
Cohesion: 0.08
Nodes (48): shock/dragon_drill.gdshader::fragment, shock/dragon_drill.gdshader::vertex, shock/eclipse.gdshader::fragment, shock/pet_particles.gd::_process, shock/pet_particles.gd::_ready, shock/pet_particles.gd::burst, shock/pet_particles.gd::clear, shock/pet_particles.gd::refresh (+40 more)

### Community 7 - "gear/treasury.gd / codex_rules.gd [7]"
Cohesion: 0.08
Nodes (52): codex_rules.gd::apply_fields, codex_rules.gd::commit, codex_rules.gd::commit_locked, codex_rules.gd::decode, codex_rules.gd::get_row, codex_rules.gd::history, codex_rules.gd::history_path, codex_rules.gd::names (+44 more)

### Community 8 - "online/client/battle.gd / online/server/raid.gd [8]"
Cohesion: 0.07
Nodes (46): online/client/battle.gd::_input, online/client/battle.gd::_process, online/client/battle.gd::_ready, online/client/battle.gd::camera_point, online/client/battle.gd::draw_online, online/client/battle.gd::join_party, online/client/battle.gd::label, online/client/battle.gd::load_state (+38 more)

### Community 9 - "hero/linh_thu.gd / shock/shatter.gd [9]"
Cohesion: 0.10
Nodes (47): hero/linh_thu.gd::act, hero/linh_thu.gd::ai, hero/linh_thu.gd::available, hero/linh_thu.gd::burst, hero/linh_thu.gd::can_cast, hero/linh_thu.gd::choose_foe, hero/linh_thu.gd::command, hero/linh_thu.gd::confirm (+39 more)

### Community 10 - "gear/inventory.gd / gear/tiles.gd [10]"
Cohesion: 0.13
Nodes (44): gear/field_loot.gd::draw, gear/inventory.gd::_init, gear/inventory.gd::attributes, gear/inventory.gd::bag, gear/inventory.gd::btn, gear/inventory.gd::compare_tip, gear/inventory.gd::draw, gear/inventory.gd::elevate (+36 more)

### Community 11 - "game.gd / hero/cultivation.gd [11]"
Cohesion: 0.12
Nodes (45): game.gd::_input, game.gd::_notification, game.gd::_ready, game.gd::accept, game.gd::airborne, game.gd::apply_settings, game.gd::begin_aim, game.gd::begin_root_roll (+37 more)

### Community 12 - "hamlet/garden.gd / hamlet/architecture.gd [12]"
Cohesion: 0.10
Nodes (43): hamlet/architecture.gd::boat, hamlet/architecture.gd::bunting, hamlet/architecture.gd::eave, hamlet/architecture.gd::fence, hamlet/architecture.gd::garlands, hamlet/architecture.gd::hall, hamlet/architecture.gd::inscribe, hamlet/architecture.gd::lantern (+35 more)

### Community 13 - "src/stage/journey.gd / data/aurora.json [13]"
Cohesion: 0.09
Nodes (39): gear/progress.gd::raw_stats, src/stage/journey.gd::allowance, src/stage/journey.gd::announce, src/stage/journey.gd::apply, src/stage/journey.gd::attack_scale, src/stage/journey.gd::base_goal, src/stage/journey.gd::boss_coins, src/stage/journey.gd::build (+31 more)

### Community 14 - "hamlet/outlands.gd / hamlet/bamboo_grove.gd [14]"
Cohesion: 0.14
Nodes (41): hamlet/bamboo_grove.gd::clump, hamlet/bamboo_grove.gd::plant, hamlet/bamboo_grove.gd::stroke, hamlet/bamboo_grove.gd::texture, hamlet/outlands.gd::add_route, hamlet/outlands.gd::ancient_site, hamlet/outlands.gd::autumn_banks, hamlet/outlands.gd::bridge_lift (+33 more)

### Community 15 - "hero/estate.gd / hero/check_initiation.gd [15]"
Cohesion: 0.10
Nodes (41): hero/check_initiation.gd::_initialize, hero/check_initiation.gd::check, hero/check_initiation.gd::check_estate, hero/check_initiation.gd::run, hero/estate.gd::advance_day, hero/estate.gd::build, hero/estate.gd::calendar, hero/estate.gd::clock_text (+33 more)

### Community 16 - "zones.gd / hamlet/layout.gd [16]"
Cohesion: 0.10
Nodes (38): hamlet/layout.gd::arch_height, hamlet/layout.gd::bank, hamlet/layout.gd::bed, hamlet/layout.gd::blocked, hamlet/layout.gd::bridge, hamlet/layout.gd::height_at, hamlet/layout.gd::point, hamlet/layout.gd::rise (+30 more)

### Community 17 - "hero/cultivation.gd / data/cultivation.json [17]"
Cohesion: 0.11
Nodes (39): hero/cultivation.gd::act, hero/cultivation.gd::active_root, hero/cultivation.gd::apply_stats, hero/cultivation.gd::ascend, hero/cultivation.gd::barrier, hero/cultivation.gd::breath_progress, hero/cultivation.gd::breath_seconds, hero/cultivation.gd::can_roll (+31 more)

### Community 18 - "hamlet/vault.gd / hamlet/arena_art.gd [18]"
Cohesion: 0.08
Nodes (34): hamlet/arena_art.gd::bone, hamlet/arena_art.gd::build, hamlet/arena_art.gd::caldera, hamlet/arena_art.gd::ground, hamlet/arena_art.gd::ossuary, hamlet/arena_art.gd::skull, hamlet/arena_art.gd::spire, hamlet/fox_haunt.gd::_process (+26 more)

### Community 19 - "addons/effekseer/src/EffekseerEffectInspector.gd / addons/effekseer/src/EffekseerEffectInspectorPlugin.gd [19]"
Cohesion: 0.10
Nodes (33): addons/effekseer/res/EffekseerEffectInspector2D.gdshader::fragment, addons/effekseer/res/EffekseerEffectInspector2D.gdshader::vertex, addons/effekseer/res/EffekseerEffectInspector3D.gdshader::fragment, addons/effekseer/res/EffekseerEffectInspector3D.gdshader::vertex, addons/effekseer/src/EffekseerEffectInspector.gd::_input_2d, addons/effekseer/src/EffekseerEffectInspector.gd::_input_3d, addons/effekseer/src/EffekseerEffectInspector.gd::_is_effect_playing, addons/effekseer/src/EffekseerEffectInspector.gd::_make_grid_mesh_2d (+25 more)

### Community 20 - "hamlet/builder.gd / hamlet/water.gdshader [20]"
Cohesion: 0.10
Nodes (33): hamlet/builder.gd::anchor, hamlet/builder.gd::bar, hamlet/builder.gd::batches, hamlet/builder.gd::begin_site, hamlet/builder.gd::block, hamlet/builder.gd::box, hamlet/builder.gd::end_site, hamlet/builder.gd::finish_faces (+25 more)

### Community 21 - "shock/tempest.gd / shock/ward.gdshader [21]"
Cohesion: 0.13
Nodes (31): hamlet/sunburst.gdshader::fragment, hamlet/sunburst.gdshader::hash1, hamlet/sunburst.gdshader::rays, hud.gd::_ready, shock/judgment.gdshader::fragment, shock/monsoon.gdshader::fragment, shock/monsoon.gdshader::mass, shock/seal_depth.gdshader::fragment (+23 more)

### Community 22 - "src/stage/loadout.gd / data/canopy.json [22]"
Cohesion: 0.10
Nodes (31): src/stage/loadout.gd::_init, src/stage/loadout.gd::access, src/stage/loadout.gd::available, src/stage/loadout.gd::awaken, src/stage/loadout.gd::buy_skin, src/stage/loadout.gd::check_day, src/stage/loadout.gd::compatible, src/stage/loadout.gd::equip_skill (+23 more)

### Community 23 - "hero/relic_art.gd / hero/relics.gd [23]"
Cohesion: 0.12
Nodes (32): hero/relic_art.gd::element, hero/relic_art.gd::forge, hero/relic_art.gd::gem, hero/relic_art.gd::gradient, hero/relic_art.gd::grip, hero/relic_art.gd::paint, hero/relic_art.gd::pair, hero/relic_art.gd::path (+24 more)

### Community 24 - "gear/draw_relics.cjs [24]"
Cohesion: 0.22
Nodes (30): gear/draw_relics.cjs::arc, gear/draw_relics.cjs::be, gear/draw_relics.cjs::both, gear/draw_relics.cjs::chunk, gear/draw_relics.cjs::cord, gear/draw_relics.cjs::disc, gear/draw_relics.cjs::flame, gear/draw_relics.cjs::gear (+22 more)

### Community 25 - "hero/main_story.gd [25]"
Cohesion: 0.16
Nodes (30): hero/main_story.gd::_init, hero/main_story.gd::amount, hero/main_story.gd::apply_wave, hero/main_story.gd::can_switch, hero/main_story.gd::command, hero/main_story.gd::defeated, hero/main_story.gd::draw, hero/main_story.gd::draw_spirits (+22 more)

### Community 26 - "hamlet/vankhe.gd [26]"
Cohesion: 0.14
Nodes (29): hamlet/vankhe.gd::_exit_tree, hamlet/vankhe.gd::actor_point, hamlet/vankhe.gd::backdrop, hamlet/vankhe.gd::billboard, hamlet/vankhe.gd::boss_floor, hamlet/vankhe.gd::build_wheel, hamlet/vankhe.gd::create, hamlet/vankhe.gd::deck_hint (+21 more)

### Community 27 - "hero/console.gd [27]"
Cohesion: 0.17
Nodes (28): hero/console.gd::apply_fields, hero/console.gd::apply_power, hero/console.gd::apply_stats, hero/console.gd::begin, hero/console.gd::button, hero/console.gd::clear_stats, hero/console.gd::close, hero/console.gd::edit (+20 more)

### Community 28 - "gear/progress.gd / src/stage/loadout.gd [28]"
Cohesion: 0.13
Nodes (26): gear/progress.gd::_init, gear/progress.gd::art_name, gear/progress.gd::base_spell, gear/progress.gd::can_change, gear/progress.gd::can_study, gear/progress.gd::cast, gear/progress.gd::cost, gear/progress.gd::draw_presets (+18 more)

### Community 29 - "hero/quang_duc.gd / hero/path_arts.gd [29]"
Cohesion: 0.15
Nodes (24): hero/path_arts.gd::cast, hero/path_arts.gd::describe, hero/path_arts.gd::draw, hero/path_arts.gd::empower, hero/path_arts.gd::hit, hero/path_arts.gd::power, hero/path_arts.gd::pulse, hero/path_arts.gd::reset (+16 more)

### Community 30 - "addons/effekseer/src/EffekseerSound.gd / hero/kitten.gd [30]"
Cohesion: 0.10
Nodes (17): addons/effekseer/src/EffekseerSound.gd::_player_finished, addons/effekseer/src/EffekseerSound.gd::check_playing, addons/effekseer/src/EffekseerSound.gd::check_playing_tag, addons/effekseer/src/EffekseerSound.gd::load_sound, addons/effekseer/src/EffekseerSound.gd::pause, addons/effekseer/src/EffekseerSound.gd::pause_tag, addons/effekseer/src/EffekseerSound.gd::play, addons/effekseer/src/EffekseerSound.gd::stop (+9 more)

### Community 31 - "hero/pilgrimage.gd [31]"
Cohesion: 0.23
Nodes (23): hero/pilgrimage.gd::account, hero/pilgrimage.gd::active, hero/pilgrimage.gd::available, hero/pilgrimage.gd::cast, hero/pilgrimage.gd::checkpoint, hero/pilgrimage.gd::defeated, hero/pilgrimage.gd::draw, hero/pilgrimage.gd::epithet (+15 more)

### Community 32 - "game.gd / âm.gd [32]"
Cohesion: 0.16
Nodes (21): actors.gd::is_creep, foe_rules.gd::domain_radius, game.gd::boss_retreat, game.gd::charge_storm, game.gd::hero_name, game.gd::impact_offset, game.gd::in_domain, game.gd::interrupt_boss (+13 more)

### Community 33 - "game.gd / hero/divine.gd [33]"
Cohesion: 0.19
Nodes (21): game.gd::burst, game.gd::combat_scale, game.gd::damage_number, game.gd::defense_power, game.gd::effect, game.gd::elite_hit, game.gd::enemy_element, game.gd::enemy_scale (+13 more)

### Community 34 - "src/stage/loadout.gd / gear/progress.gd [34]"
Cohesion: 0.20
Nodes (22): gear/progress.gd::calculate_stats, gear/progress.gd::compare, gear/progress.gd::quick_equip, src/stage/loadout.gd::affixes, src/stage/loadout.gd::change_class, src/stage/loadout.gd::clear_forge, src/stage/loadout.gd::factor, src/stage/loadout.gd::fits (+14 more)

### Community 35 - "src/stage/journal.gd / src/stage/loadout.gd [35]"
Cohesion: 0.16
Nodes (19): src/stage/journal.gd::attempts_left, src/stage/journal.gd::claim, src/stage/journal.gd::claimed, src/stage/journal.gd::eligible, src/stage/journal.gd::enhance, src/stage/journal.gd::growth, src/stage/journal.gd::multiplier, src/stage/journal.gd::odds (+11 more)

### Community 36 - "hero/season.gd / game.gd [36]"
Cohesion: 0.17
Nodes (20): game.gd::kill_xp, game.gd::load_state, gear/field_loot.gd::restore, hero/linh_thu.gd::restore, hero/season.gd::activity, hero/season.gd::cap, hero/season.gd::day_key, hero/season.gd::delta_pct (+12 more)

### Community 37 - "sky.gd / hamlet/wildflowers.gd [37]"
Cohesion: 0.19
Nodes (17): hamlet/wildflowers.gd::flourish, hamlet/wildflowers.gd::flower, hamlet/wildflowers.gd::open_ground, hamlet/wildflowers.gd::plant, hamlet/wildflowers.gd::populate, hamlet/wildflowers.gd::prepare, hamlet/wildflowers.gd::torch, hero/check_claw.gd::_initialize (+9 more)

### Community 38 - "services/economy/src/rules.ts [38]"
Cohesion: 0.26
Nodes (19): services/economy/src/rules.ts::available, services/economy/src/rules.ts::award, services/economy/src/rules.ts::begin, services/economy/src/rules.ts::buyMissing, services/economy/src/rules.ts::check, services/economy/src/rules.ts::cost, services/economy/src/rules.ts::cultivate, services/economy/src/rules.ts::day (+11 more)

### Community 39 - "game.gd / hero/motion.gd [39]"
Cohesion: 0.15
Nodes (19): game.gd::_process, game.gd::access_zone, game.gd::add_foe, game.gd::base_stats, game.gd::boss_unlocked, game.gd::camera_point, game.gd::camp_history, game.gd::camp_spot (+11 more)

### Community 40 - "hero/village_law.gd / game.gd [40]"
Cohesion: 0.19
Nodes (17): game.gd::dangerous, game.gd::gate_hint, game.gd::route_to, game.gd::threat, game.gd::travel, hero/pilgrimage.gd::lock_hint, hero/village_cut.gdshader::fragment, hero/village_law.gd::_draw (+9 more)

### Community 41 - "world.gd / hamlet/scenery.gd [41]"
Cohesion: 0.15
Nodes (18): hamlet/scenery.gd::refresh, hamlet/transit.gd::sync, world.gd::_draw, world.gd::_exit_tree, world.gd::_ready, world.gd::apply_shadows, world.gd::build_portals, world.gd::circle (+10 more)

### Community 42 - "gear/field_loot.gd / game.gd [42]"
Cohesion: 0.20
Nodes (17): game.gd::advance, game.gd::click_object, game.gd::defeat, game.gd::finish_boss, game.gd::interact, game.gd::save_state, gear/field_loot.gd::available, gear/field_loot.gd::boss_goal (+9 more)

### Community 43 - "src/stage/loadout.gd / src/stage/journal.gd [43]"
Cohesion: 0.18
Nodes (17): src/stage/journal.gd::lines, src/stage/loadout.gd::apply_progression, src/stage/loadout.gd::bonus, src/stage/loadout.gd::bonus_drop, src/stage/loadout.gd::coin_bonus, src/stage/loadout.gd::improve, src/stage/loadout.gd::key_of, src/stage/loadout.gd::node (+9 more)

### Community 44 - "hamlet/transit.gd / hamlet/portal.gdshader [44]"
Cohesion: 0.22
Nodes (12): hamlet/portal.gdshader::fragment, hamlet/portal.gdshader::noise2, hamlet/portal_glow.gdshader::fragment, hamlet/transit.gd::bloom, hamlet/transit.gd::build, hamlet/transit.gd::crown, hamlet/transit.gd::face, hamlet/transit.gd::glyph_atlas (+4 more)

### Community 45 - "addons/effekseer/plugin.gd [45]"
Cohesion: 0.22
Nodes (12): addons/effekseer/plugin.gd::_clear, addons/effekseer/plugin.gd::_disable_plugin, addons/effekseer/plugin.gd::_edit, addons/effekseer/plugin.gd::_enter_tree, addons/effekseer/plugin.gd::_exit_tree, addons/effekseer/plugin.gd::_handles, addons/effekseer/plugin.gd::_make_visible, addons/effekseer/plugin.gd::add_editor_setting (+4 more)

### Community 46 - "addons/effekseer/src/EffekseerEditorMenu.gd [46]"
Cohesion: 0.22
Nodes (12): addons/effekseer/src/EffekseerEditorMenu.gd::_enter_tree, addons/effekseer/src/EffekseerEditorMenu.gd::_exit_tree, addons/effekseer/src/EffekseerEditorMenu.gd::_find_viewports, addons/effekseer/src/EffekseerEditorMenu.gd::_on_editor_play_button_pressed, addons/effekseer/src/EffekseerEditorMenu.gd::_process, addons/effekseer/src/EffekseerEditorMenu.gd::_set_editor_play_button_state, addons/effekseer/src/EffekseerEditorMenu.gd::_update_editor_play_button_state, addons/effekseer/src/EffekseerEditorMenu.gd::clear (+4 more)

### Community 47 - "addons/effekseer/src/EffekseerEffectImportPlugin.gd [47]"
Cohesion: 0.17
Nodes (12): addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_import_options, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_import_order, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_importer_name, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_option_visibility, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_preset_count, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_preset_name, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_priority, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_recognized_extensions (+4 more)

### Community 48 - "addons/effekseer/src/EffekseerResourceImportPlugin.gd [48]"
Cohesion: 0.17
Nodes (12): addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_import_options, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_import_order, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_importer_name, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_option_visibility, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_preset_count, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_preset_name, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_priority, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_recognized_extensions (+4 more)

### Community 49 - "src/stage/loadout.gd / gear/progress.gd [49]"
Cohesion: 0.22
Nodes (13): gear/progress.gd::collect, gear/progress.gd::serialize, src/stage/loadout.gd::add, src/stage/loadout.gd::can_fuse, src/stage/loadout.gd::count, src/stage/loadout.gd::forge, src/stage/loadout.gd::forge_code, src/stage/loadout.gd::forge_fee (+5 more)

### Community 50 - "hero/check_hunt.gd / gear/realm_power.gd [50]"
Cohesion: 0.37
Nodes (11): gear/realm_power.gd::apply, gear/realm_power.gd::floor_power, gear/realm_power.gd::total, hero/check_hunt.gd::_initialize, hero/check_hunt.gd::check, hero/check_hunt.gd::check_area, hero/check_hunt.gd::check_boss, hero/check_hunt.gd::check_garden (+3 more)

### Community 51 - "src/stage/loot_service.gd / data/chests.json [51]"
Cohesion: 0.32
Nodes (10): src/stage/loadout.gd::open_many, src/stage/loot_service.gd::_init, src/stage/loot_service.gd::boss_rewards, src/stage/loot_service.gd::chest, src/stage/loot_service.gd::enhance, src/stage/loot_service.gd::flask, src/stage/loot_service.gd::materials, src/stage/loot_service.gd::odds (+2 more)

### Community 52 - "services/economy/src/store.ts [52]"
Cohesion: 0.26
Nodes (11): services/economy/src/store.ts::createCharacter, services/economy/src/store.ts::destination, services/economy/src/store.ts::execute, services/economy/src/store.ts::finishRaid, services/economy/src/store.ts::login, services/economy/src/store.ts::openPool, services/economy/src/store.ts::pack, services/economy/src/store.ts::pay (+3 more)

### Community 53 - "src/stage/companion.gd / data/party.json [53]"
Cohesion: 0.25
Nodes (8): src/stage/companion.gd::awake, src/stage/companion.gd::claim, src/stage/companion.gd::eligible, src/stage/companion.gd::factor, src/stage/companion.gd::passives, src/stage/companion.gd::power, src/stage/companion.gd::status, src/stage/companion.gd::unlocked

### Community 54 - "hero/titles.gd [54]"
Cohesion: 0.31
Nodes (10): hero/titles.gd::badge, hero/titles.gd::choose, hero/titles.gd::current, hero/titles.gd::draw, hero/titles.gd::level_ink, hero/titles.gd::moon_title, hero/titles.gd::progress, hero/titles.gd::realm_ink (+2 more)

### Community 55 - "game.gd / hero/estate.gd [55]"
Cohesion: 0.36
Nodes (9): game.gd::field_target, game.gd::goal, game.gd::guide, game.gd::near, game.gd::practice_goal, hero/estate.gd::scouting, hero/estate.gd::survey, hero/estate.gd::survey_location (+1 more)

### Community 56 - "hero/companion.gd [56]"
Cohesion: 0.42
Nodes (8): hero/companion.gd::_draw, hero/companion.gd::_ready, hero/companion.gd::joint, hero/companion.gd::light, hero/companion.gd::piece, hero/companion.gd::serpent, hero/companion.gd::spine, hero/companion.gd::wisp

### Community 57 - "services/economy/src/story.ts [57]"
Cohesion: 0.39
Nodes (8): services/economy/src/story.ts::add, services/economy/src/story.ts::changePath, services/economy/src/story.ts::craft, services/economy/src/story.ts::guide, services/economy/src/story.ts::hunt, services/economy/src/story.ts::meditate, services/economy/src/story.ts::story, services/economy/src/story.ts::tutorial

### Community 58 - "shock/quy_fx.gd [58]"
Cohesion: 0.67
Nodes (8): shock/quy_fx.gd::_draw, shock/quy_fx.gd::arc_at, shock/quy_fx.gd::beam, shock/quy_fx.gd::light, shock/quy_fx.gd::motes, shock/quy_fx.gd::scorch, shock/quy_fx.gd::shockwave, shock/quy_fx.gd::treasures

### Community 59 - "hero/test_beasts.gd / TEST Linh Thu.cmd [59]"
Cohesion: 0.39
Nodes (6): hero/test_beasts.gd::_initialize, hero/test_beasts.gd::cards, hero/test_beasts.gd::controls, hero/test_beasts.gd::run, hero/test_beasts.gd::show_cards, hero/test_beasts.gd::visit

### Community 60 - "services/economy/src/party.ts [60]"
Cohesion: 0.40
Nodes (5): services/economy/src/party.ts::eligible, services/economy/src/party.ts::encounter, services/economy/src/party.ts::marked, services/economy/src/party.ts::seal, services/economy/src/party.ts::split

### Community 61 - "tests/online/balance.mjs [61]"
Cohesion: 0.53
Nodes (5): tests/online/balance.mjs::award, tests/online/balance.mjs::check, tests/online/balance.mjs::forge, tests/online/balance.mjs::mobMicro, tests/online/balance.mjs::need

### Community 62 - "hamlet/forage.gd / hamlet/vankhe.gd [62]"
Cohesion: 0.60
Nodes (4): hamlet/forage.gd::build, hamlet/forage.gd::lotus, hamlet/forage.gd::quartz, hamlet/vankhe.gd::populate

### Community 63 - "hero/check_console.gd [63]"
Cohesion: 0.60
Nodes (4): hero/check_console.gd::_initialize, hero/check_console.gd::check, hero/check_console.gd::key, hero/check_console.gd::run

### Community 64 - "hero/check_expansion.gd [64]"
Cohesion: 0.70
Nodes (4): hero/check_expansion.gd::_initialize, hero/check_expansion.gd::check, hero/check_expansion.gd::check_wilds, hero/check_expansion.gd::run

### Community 65 - "hero/contributions.gd [65]"
Cohesion: 0.60
Nodes (4): hero/contributions.gd::draw, hero/contributions.gd::hit, hero/contributions.gd::owner, hero/contributions.gd::top

### Community 66 - "shock/electric.gd [66]"
Cohesion: 0.60
Nodes (4): shock/electric.gd::_draw, shock/electric.gd::_ready, shock/electric.gd::illuminate, shock/electric.gd::sheet

### Community 70 - "addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd [70]"
Cohesion: 0.50
Nodes (3): addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd::_get_gizmo_name, addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd::_has_gizmo, addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd::_redraw

### Community 71 - "hero/check_cultivation.gd [71]"
Cohesion: 0.67
Nodes (3): hero/check_cultivation.gd::_initialize, hero/check_cultivation.gd::check, hero/check_cultivation.gd::run

### Community 72 - "hero/check_market.gd [72]"
Cohesion: 0.67
Nodes (3): hero/check_market.gd::_initialize, hero/check_market.gd::check, hero/check_market.gd::run

### Community 73 - "hero/test_xich_uyen.gd [73]"
Cohesion: 0.50
Nodes (3): hero/test_xich_uyen.gd::_initialize, hero/test_xich_uyen.gd::on_key, hero/test_xich_uyen.gd::run

## Knowledge Gaps
- **213 isolated node(s):** `actors.gd::beast_pose_key`, `addons/effekseer/plugin.gd::_exit_tree`, `addons/effekseer/plugin.gd::_handles`, `addons/effekseer/plugin.gd::_edit`, `addons/effekseer/plugin.gd::_clear` (+208 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 249 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **22 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `game.gd::close_game` connect `game.gd / hero/cultivation.gd [11]` to `addons/effekseer/src/EffekseerSound.gd / hero/kitten.gd [30]`, `gear/field_loot.gd / game.gd [42]`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Are the 22 inferred relationships involving `game.gd::_process` (e.g. with `gear/field_loot.gd::tick` and `gear/progress.gd::tick`) actually correct?**
  _`game.gd::_process` has 22 INFERRED edges - model-reasoned connections that need verification._
- **What connects `actors.gd::beast_pose_key`, `addons/effekseer/plugin.gd::_exit_tree`, `addons/effekseer/plugin.gd::_handles` to the rest of the system?**
  _213 weakly-connected nodes found - possible missing edges._
- **Should `hero/entry.gd / hero/awakening.gd [0]` be split into smaller, more focused modules?**
  _Cohesion score 0.061088485746019994 - nodes in this community are weakly interconnected._
- **Why does `game.gd::save_state` connect `gear/field_loot.gd / game.gd [42]` to `hero/linh_thu.gd / shock/shatter.gd [9]`, `hero/estate.gd / hero/check_initiation.gd [15]`, `hero/cultivation.gd / data/cultivation.json [17]`, `hero/pilgrimage.gd [31]`, `hero/season.gd / game.gd [36]`, `hero/village_law.gd / game.gd [40]`, `src/stage/loadout.gd / gear/progress.gd [49]`, `hero/titles.gd [54]`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **Are the 11 inferred relationships involving `game.gd::_input` (e.g. with `gear/progress.gd::cast` and `hero/awakening.gd::handle`) actually correct?**
  _`game.gd::_input` has 11 INFERRED edges - model-reasoned connections that need verification._
- **Should `gear/canopy.gd / hero/check_story.gd [1]` be split into smaller, more focused modules?**
  _Cohesion score 0.06169772256728778 - nodes in this community are weakly interconnected._