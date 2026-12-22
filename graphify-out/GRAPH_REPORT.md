# Graph Report - thiên nghịch  (2026-12-22)

## Corpus Check
- 211 files · ~112,542 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 2052 nodes · 4929 edges · 96 communities (72 shown, 24 thin omitted)
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 388 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- hamlet/forbidden.gd / zones.gd [0]
- hud.gd / hero/atlas.gd [1]
- hero/entry.gd / hero/awakening.gd [2]
- hero/quy_battle.gd / hamlet/vault.gd [3]
- actors.gd / hero/cultivation_panel.gd [4]
- gear/canopy.gd / hero/check_story.gd [5]
- gear/treasury.gd / codex_rules.gd [6]
- hamlet/outlands.gd / hamlet/villages.gd [7]
- shock/spirit_fx.gd / shock/sunder_fx.gd [8]
- hero/van_tri.gd [9]
- online/client/battle.gd / online/server/raid.gd [10]
- hero/pilgrimage.gd / hero/emissary.gd [11]
- hero/linh_thu.gd / shock/shatter.gd [12]
- gear/inventory.gd / gear/tiles.gd [13]
- hero/estate.gd / game.gd [14]
- hero/cultivation.gd / hero/check_initiation.gd [15]
- hamlet/garden.gd / hamlet/architecture.gd [16]
- src/stage/journey.gd / data/aurora.json [17]
- src/stage/loadout.gd / data/canopy.json [18]
- addons/effekseer/src/EffekseerEffectInspector.gd / addons/effekseer/src/EffekseerEffectInspectorPlugin.gd [19]
- hamlet/builder.gd / hamlet/water.gdshader [20]
- game.gd / hero/cultivation.gd [21]
- hero/relic_art.gd / hero/relics.gd [22]
- src/stage/loadout.gd / gear/progress.gd [23]
- hero/main_story.gd [24]
- shock/tempest.gd / shock/ward.gdshader [25]
- gear/progress.gd / src/stage/loadout.gd [26]
- game.gd / hero/divine.gd [27]
- gear/draw_relics.cjs [28]
- hamlet/vankhe.gd [29]
- hero/herbalist.gd / hamlet/forage.gd [30]
- hero/console.gd [31]
- hero/quang_duc.gd / hero/path_arts.gd [32]
- addons/effekseer/src/EffekseerSound.gd / hero/kitten.gd [33]
- game.gd / hero/herbalist.gd [34]
- sky.gd / hamlet/wildflowers.gd [35]
- world.gd / hamlet/scenery.gd [36]
- services/economy/src/rules.ts [37]
- src/stage/journal.gd / data/journal.json [38]
- game.gd / hero/contributions.gd [39]
- hero/season.gd / game.gd [40]
- src/stage/loadout.gd [41]
- game.gd / foe_rules.gd [42]
- hamlet/transit.gd / hamlet/portal.gdshader [43]
- gear/field_loot.gd / game.gd [44]
- addons/effekseer/plugin.gd [45]
- addons/effekseer/src/EffekseerEditorMenu.gd [46]
- addons/effekseer/src/EffekseerEffectImportPlugin.gd [47]
- addons/effekseer/src/EffekseerResourceImportPlugin.gd [48]
- hero/check_hunt.gd / gear/realm_power.gd [49]
- src/stage/loot_service.gd / data/chests.json [50]
- hero/village_law.gd / hero/village_cut.gdshader [51]
- services/economy/src/store.ts [52]
- src/stage/companion.gd / data/party.json [53]
- hamlet/scenery.gd / hamlet/scenery.gdshader [54]
- hero/titles.gd [55]
- hero/companion.gd [56]
- services/economy/src/story.ts [57]
- shock/quy_fx.gd [58]
- hero/test_beasts.gd / TEST Linh Thu.cmd [59]
- game.gd / hero/pilgrimage.gd [60]
- âm.gd / game.gd [61]
- services/economy/src/party.ts [62]
- tests/online/balance.mjs [63]
- hero/check_console.gd [64]
- hero/check_expansion.gd [65]
- shock/electric.gd [66]
- hero/test_trial.gd / TEST Do Kiep.cmd [67]
- hero/test_market.gd / TEST Kho Do.cmd [68]
- hero/test_judgment.gd / TEST Tram Hon.cmd [69]
- addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd [70]
- hero/check_cultivation.gd [71]
- hero/check_market.gd [72]
- hero/check_recall.gd [73]
- hero/test_xich_uyen.gd [74]
- hamlet/fracture.gd [75]
- hero/check_waypoint.gd [76]
- hero/test_cultivation.gd [77]
- pet_bench.gd [78]
- tests/online/run.gd [79]
- hero/check_arena_scenery.gd [80]
- hero/check_feedback.gd [81]
- services/economy/src/gateway.ts [82]
- tests/online/network.mjs [83]

## God Nodes (most connected - your core abstractions)
1. `game.gd::_process` - 38 edges
2. `game.gd::_input` - 34 edges
3. `game.gd::change_zone` - 30 edges
4. `game.gd::cast` - 29 edges
5. `game.gd::say` - 28 edges
6. `game.gd::defeat` - 27 edges
7. `hero/van_tri.gd::poly` - 26 edges
8. `âm.gd::play` - 25 edges
9. `game.gd::save_state` - 24 edges
10. `game.gd::interact` - 24 edges

## Surprising Connections (you probably didn't know these)
- `game.gd::save_state` --calls--> `hero/cultivation.gd::serialize`  [INFERRED]
  game.gd → hero/cultivation.gd
- `game.gd::save_state` --calls--> `hero/estate.gd::record`  [INFERRED]
  game.gd → hero/estate.gd
- `game.gd::save_state` --calls--> `hero/herbalist.gd::record`  [INFERRED]
  game.gd → hero/herbalist.gd
- `game.gd::save_state` --calls--> `hero/linh_thu.gd::save`  [INFERRED]
  game.gd → hero/linh_thu.gd
- `game.gd::save_state` --calls--> `hero/main_story.gd::record`  [INFERRED]
  game.gd → hero/main_story.gd

## Import Cycles
- None detected.

## Communities (96 total, 24 thin omitted)

### Community 0 - "hamlet/forbidden.gd / zones.gd [0]"
Cohesion: 0.06
Nodes (73): hamlet/forbidden.gd::arch, hamlet/forbidden.gd::axis, hamlet/forbidden.gd::banks, hamlet/forbidden.gd::blocked, hamlet/forbidden.gd::bridge, hamlet/forbidden.gd::build, hamlet/forbidden.gd::channel, hamlet/forbidden.gd::crossing (+65 more)

### Community 1 - "hud.gd / hero/atlas.gd [1]"
Cohesion: 0.07
Nodes (75): hamlet/sunburst.gdshader::fragment, hamlet/sunburst.gdshader::hash1, hamlet/sunburst.gdshader::rays, hero/atlas.gd::build, hero/atlas.gd::captions, hero/atlas.gd::compass, hero/atlas.gd::district, hero/atlas.gd::draw (+67 more)

### Community 2 - "hero/entry.gd / hero/awakening.gd [2]"
Cohesion: 0.06
Nodes (70): hero/awakening.gd::_init, hero/awakening.gd::draw_front, hero/awakening.gd::draw_overlay, hero/awakening.gd::draw_scenery, hero/awakening.gd::finish, hero/awakening.gd::halo, hero/awakening.gd::handle, hero/awakening.gd::lotus (+62 more)

### Community 3 - "hero/quy_battle.gd / hamlet/vault.gd [3]"
Cohesion: 0.05
Nodes (64): foe_rules.gd::next_enabled, foe_rules.gd::skill, hamlet/arena_art.gd::bone, hamlet/arena_art.gd::build, hamlet/arena_art.gd::caldera, hamlet/arena_art.gd::ground, hamlet/arena_art.gd::ossuary, hamlet/arena_art.gd::skull (+56 more)

### Community 4 - "actors.gd / hero/cultivation_panel.gd [4]"
Cohesion: 0.05
Nodes (60): actors.gd::_draw, actors.gd::beast_pose_key, actors.gd::beast_rig, actors.gd::disc, actors.gd::draw_beast_aura, actors.gd::flap_wing, actors.gd::human, actors.gd::is_creep (+52 more)

### Community 5 - "gear/canopy.gd / hero/check_story.gd [5]"
Cohesion: 0.06
Nodes (64): gear/canopy.gd::background, gear/canopy.gd::card, gear/canopy.gd::details, gear/canopy.gd::draw, gear/canopy.gd::glyph, gear/canopy.gd::icon, gear/canopy.gd::level, gear/canopy.gd::name_of (+56 more)

### Community 6 - "gear/treasury.gd / codex_rules.gd [6]"
Cohesion: 0.07
Nodes (54): codex_rules.gd::apply_fields, codex_rules.gd::commit, codex_rules.gd::commit_locked, codex_rules.gd::decode, codex_rules.gd::get_row, codex_rules.gd::history, codex_rules.gd::history_path, codex_rules.gd::names (+46 more)

### Community 7 - "hamlet/outlands.gd / hamlet/villages.gd [7]"
Cohesion: 0.10
Nodes (54): hamlet/bamboo_grove.gd::clump, hamlet/bamboo_grove.gd::plant, hamlet/bamboo_grove.gd::stroke, hamlet/bamboo_grove.gd::texture, hamlet/outlands.gd::add_route, hamlet/outlands.gd::ancient_site, hamlet/outlands.gd::autumn_banks, hamlet/outlands.gd::bridge_lift (+46 more)

### Community 8 - "shock/spirit_fx.gd / shock/sunder_fx.gd [8]"
Cohesion: 0.08
Nodes (48): shock/dragon_drill.gdshader::fragment, shock/dragon_drill.gdshader::vertex, shock/eclipse.gdshader::fragment, shock/pet_particles.gd::_process, shock/pet_particles.gd::_ready, shock/pet_particles.gd::burst, shock/pet_particles.gd::clear, shock/pet_particles.gd::refresh (+40 more)

### Community 9 - "hero/van_tri.gd [9]"
Cohesion: 0.14
Nodes (54): hero/van_tri.gd::_draw, hero/van_tri.gd::apply_spine, hero/van_tri.gd::axial_boot, hero/van_tri.gd::axial_coat, hero/van_tri.gd::axial_crown, hero/van_tri.gd::back_head, hero/van_tri.gd::belt_ribbons, hero/van_tri.gd::blade_tip (+46 more)

### Community 10 - "online/client/battle.gd / online/server/raid.gd [10]"
Cohesion: 0.07
Nodes (46): online/client/battle.gd::_input, online/client/battle.gd::_process, online/client/battle.gd::_ready, online/client/battle.gd::camera_point, online/client/battle.gd::draw_online, online/client/battle.gd::join_party, online/client/battle.gd::label, online/client/battle.gd::load_state (+38 more)

### Community 11 - "hero/pilgrimage.gd / hero/emissary.gd [11]"
Cohesion: 0.09
Nodes (47): foe_rules.gd::apply, foe_rules.gd::armor_damage, foe_rules.gd::id_for, foe_rules.gd::inside_circle, foe_rules.gd::inside_lane, foe_rules.gd::recover_armor, foe_rules.gd::refresh, foe_rules.gd::restore_armor (+39 more)

### Community 12 - "hero/linh_thu.gd / shock/shatter.gd [12]"
Cohesion: 0.10
Nodes (47): hero/linh_thu.gd::act, hero/linh_thu.gd::ai, hero/linh_thu.gd::available, hero/linh_thu.gd::burst, hero/linh_thu.gd::can_cast, hero/linh_thu.gd::choose_foe, hero/linh_thu.gd::command, hero/linh_thu.gd::confirm (+39 more)

### Community 13 - "gear/inventory.gd / gear/tiles.gd [13]"
Cohesion: 0.12
Nodes (45): gear/field_loot.gd::draw, gear/inventory.gd::_init, gear/inventory.gd::attributes, gear/inventory.gd::bag, gear/inventory.gd::btn, gear/inventory.gd::compare_tip, gear/inventory.gd::draw, gear/inventory.gd::elevate (+37 more)

### Community 14 - "hero/estate.gd / game.gd [14]"
Cohesion: 0.09
Nodes (46): game.gd::field_target, game.gd::goal, game.gd::guide, hero/estate.gd::advance_day, hero/estate.gd::build, hero/estate.gd::calendar, hero/estate.gd::clock_text, hero/estate.gd::command (+38 more)

### Community 15 - "hero/cultivation.gd / hero/check_initiation.gd [15]"
Cohesion: 0.10
Nodes (43): hero/check_initiation.gd::_initialize, hero/check_initiation.gd::check, hero/check_initiation.gd::check_estate, hero/check_initiation.gd::run, hero/cultivation.gd::act, hero/cultivation.gd::active_root, hero/cultivation.gd::apply_stats, hero/cultivation.gd::ascend (+35 more)

### Community 16 - "hamlet/garden.gd / hamlet/architecture.gd [16]"
Cohesion: 0.10
Nodes (43): hamlet/architecture.gd::boat, hamlet/architecture.gd::bunting, hamlet/architecture.gd::eave, hamlet/architecture.gd::fence, hamlet/architecture.gd::garlands, hamlet/architecture.gd::hall, hamlet/architecture.gd::inscribe, hamlet/architecture.gd::lantern (+35 more)

### Community 17 - "src/stage/journey.gd / data/aurora.json [17]"
Cohesion: 0.09
Nodes (39): src/stage/journey.gd::allowance, src/stage/journey.gd::announce, src/stage/journey.gd::apply, src/stage/journey.gd::attack_scale, src/stage/journey.gd::base_goal, src/stage/journey.gd::boss_coins, src/stage/journey.gd::build, src/stage/journey.gd::chief (+31 more)

### Community 18 - "src/stage/loadout.gd / data/canopy.json [18]"
Cohesion: 0.09
Nodes (34): src/stage/loadout.gd::_init, src/stage/loadout.gd::available, src/stage/loadout.gd::awaken, src/stage/loadout.gd::base, src/stage/loadout.gd::buy_skin, src/stage/loadout.gd::check_day, src/stage/loadout.gd::equip_skill, src/stage/loadout.gd::equipped_branch (+26 more)

### Community 19 - "addons/effekseer/src/EffekseerEffectInspector.gd / addons/effekseer/src/EffekseerEffectInspectorPlugin.gd [19]"
Cohesion: 0.10
Nodes (33): addons/effekseer/res/EffekseerEffectInspector2D.gdshader::fragment, addons/effekseer/res/EffekseerEffectInspector2D.gdshader::vertex, addons/effekseer/res/EffekseerEffectInspector3D.gdshader::fragment, addons/effekseer/res/EffekseerEffectInspector3D.gdshader::vertex, addons/effekseer/src/EffekseerEffectInspector.gd::_input_2d, addons/effekseer/src/EffekseerEffectInspector.gd::_input_3d, addons/effekseer/src/EffekseerEffectInspector.gd::_is_effect_playing, addons/effekseer/src/EffekseerEffectInspector.gd::_make_grid_mesh_2d (+25 more)

### Community 20 - "hamlet/builder.gd / hamlet/water.gdshader [20]"
Cohesion: 0.10
Nodes (34): hamlet/builder.gd::anchor, hamlet/builder.gd::bar, hamlet/builder.gd::batches, hamlet/builder.gd::begin_site, hamlet/builder.gd::block, hamlet/builder.gd::box, hamlet/builder.gd::end_site, hamlet/builder.gd::finish_faces (+26 more)

### Community 21 - "game.gd / hero/cultivation.gd [21]"
Cohesion: 0.18
Nodes (34): game.gd::_input, game.gd::_notification, game.gd::accept, game.gd::advance, game.gd::airborne, game.gd::begin_aim, game.gd::begin_root_roll, game.gd::camp_kill (+26 more)

### Community 22 - "hero/relic_art.gd / hero/relics.gd [22]"
Cohesion: 0.12
Nodes (32): hero/relic_art.gd::element, hero/relic_art.gd::forge, hero/relic_art.gd::gem, hero/relic_art.gd::gradient, hero/relic_art.gd::grip, hero/relic_art.gd::paint, hero/relic_art.gd::pair, hero/relic_art.gd::path (+24 more)

### Community 23 - "src/stage/loadout.gd / gear/progress.gd [23]"
Cohesion: 0.14
Nodes (33): gear/progress.gd::compare, gear/progress.gd::quick_equip, gear/progress.gd::serialize, src/stage/loadout.gd::access, src/stage/loadout.gd::add, src/stage/loadout.gd::can_fuse, src/stage/loadout.gd::change_class, src/stage/loadout.gd::clear_forge (+25 more)

### Community 24 - "hero/main_story.gd [24]"
Cohesion: 0.16
Nodes (31): hero/main_story.gd::_init, hero/main_story.gd::amount, hero/main_story.gd::apply_wave, hero/main_story.gd::can_switch, hero/main_story.gd::command, hero/main_story.gd::defeated, hero/main_story.gd::draw, hero/main_story.gd::draw_spirits (+23 more)

### Community 25 - "shock/tempest.gd / shock/ward.gdshader [25]"
Cohesion: 0.16
Nodes (27): shock/judgment.gdshader::fragment, shock/monsoon.gdshader::fragment, shock/monsoon.gdshader::mass, shock/seal_depth.gdshader::fragment, shock/tempest.gd::_draw, shock/tempest.gd::_ready, shock/tempest.gd::build_ward, shock/tempest.gd::cancel (+19 more)

### Community 26 - "gear/progress.gd / src/stage/loadout.gd [26]"
Cohesion: 0.13
Nodes (29): gear/progress.gd::art_name, gear/progress.gd::base_spell, gear/progress.gd::calculate_stats, gear/progress.gd::can_change, gear/progress.gd::can_study, gear/progress.gd::cast, gear/progress.gd::cooldown_factor, gear/progress.gd::cost (+21 more)

### Community 27 - "game.gd / hero/divine.gd [27]"
Cohesion: 0.13
Nodes (30): game.gd::burst, game.gd::cast, game.gd::combat_scale, game.gd::damage_number, game.gd::defense_power, game.gd::effect, game.gd::elite_hit, game.gd::enemy_element (+22 more)

### Community 28 - "gear/draw_relics.cjs [28]"
Cohesion: 0.22
Nodes (30): gear/draw_relics.cjs::arc, gear/draw_relics.cjs::be, gear/draw_relics.cjs::both, gear/draw_relics.cjs::chunk, gear/draw_relics.cjs::cord, gear/draw_relics.cjs::disc, gear/draw_relics.cjs::flame, gear/draw_relics.cjs::gear (+22 more)

### Community 29 - "hamlet/vankhe.gd [29]"
Cohesion: 0.13
Nodes (30): hamlet/vankhe.gd::_exit_tree, hamlet/vankhe.gd::actor_point, hamlet/vankhe.gd::backdrop, hamlet/vankhe.gd::billboard, hamlet/vankhe.gd::boss_floor, hamlet/vankhe.gd::build_wheel, hamlet/vankhe.gd::create, hamlet/vankhe.gd::deck_hint (+22 more)

### Community 30 - "hero/herbalist.gd / hamlet/forage.gd [30]"
Cohesion: 0.10
Nodes (25): hamlet/forage.gd::build, hamlet/forage.gd::lotus, hamlet/forage.gd::quartz, hamlet/forage.gd::spirit, hero/bach_halo.gdshader::fragment, hero/check_herbalist.gd::shot, hero/check_herbalist.gd::verify, hero/herbalist.gd::animate (+17 more)

### Community 31 - "hero/console.gd [31]"
Cohesion: 0.17
Nodes (28): hero/console.gd::apply_fields, hero/console.gd::apply_power, hero/console.gd::apply_stats, hero/console.gd::begin, hero/console.gd::button, hero/console.gd::clear_stats, hero/console.gd::close, hero/console.gd::edit (+20 more)

### Community 32 - "hero/quang_duc.gd / hero/path_arts.gd [32]"
Cohesion: 0.15
Nodes (24): hero/path_arts.gd::cast, hero/path_arts.gd::describe, hero/path_arts.gd::draw, hero/path_arts.gd::empower, hero/path_arts.gd::hit, hero/path_arts.gd::power, hero/path_arts.gd::pulse, hero/path_arts.gd::reset (+16 more)

### Community 33 - "addons/effekseer/src/EffekseerSound.gd / hero/kitten.gd [33]"
Cohesion: 0.10
Nodes (17): addons/effekseer/src/EffekseerSound.gd::_player_finished, addons/effekseer/src/EffekseerSound.gd::check_playing, addons/effekseer/src/EffekseerSound.gd::check_playing_tag, addons/effekseer/src/EffekseerSound.gd::load_sound, addons/effekseer/src/EffekseerSound.gd::pause, addons/effekseer/src/EffekseerSound.gd::pause_tag, addons/effekseer/src/EffekseerSound.gd::play, addons/effekseer/src/EffekseerSound.gd::stop (+9 more)

### Community 34 - "game.gd / hero/herbalist.gd [34]"
Cohesion: 0.14
Nodes (21): game.gd::_process, game.gd::_ready, game.gd::apply_settings, game.gd::boss_unlocked, game.gd::camera_point, game.gd::change_zone, game.gd::load_state, game.gd::maxhp (+13 more)

### Community 35 - "sky.gd / hamlet/wildflowers.gd [35]"
Cohesion: 0.20
Nodes (17): hamlet/wildflowers.gd::flourish, hamlet/wildflowers.gd::flower, hamlet/wildflowers.gd::open_ground, hamlet/wildflowers.gd::plant, hamlet/wildflowers.gd::populate, hamlet/wildflowers.gd::prepare, hamlet/wildflowers.gd::torch, hero/check_claw.gd::_initialize (+9 more)

### Community 36 - "world.gd / hamlet/scenery.gd [36]"
Cohesion: 0.15
Nodes (19): hamlet/scenery.gd::refresh, hamlet/transit.gd::sync, world.gd::_draw, world.gd::_exit_tree, world.gd::_ready, world.gd::apply_shadows, world.gd::build_portals, world.gd::circle (+11 more)

### Community 37 - "services/economy/src/rules.ts [37]"
Cohesion: 0.26
Nodes (19): services/economy/src/rules.ts::available, services/economy/src/rules.ts::award, services/economy/src/rules.ts::begin, services/economy/src/rules.ts::buyMissing, services/economy/src/rules.ts::check, services/economy/src/rules.ts::cost, services/economy/src/rules.ts::cultivate, services/economy/src/rules.ts::day (+11 more)

### Community 38 - "src/stage/journal.gd / data/journal.json [38]"
Cohesion: 0.19
Nodes (17): src/stage/journal.gd::attempts_left, src/stage/journal.gd::claim, src/stage/journal.gd::claimed, src/stage/journal.gd::eligible, src/stage/journal.gd::enhance, src/stage/journal.gd::growth, src/stage/journal.gd::lines, src/stage/journal.gd::multiplier (+9 more)

### Community 39 - "game.gd / hero/contributions.gd [39]"
Cohesion: 0.15
Nodes (15): game.gd::close_game, game.gd::need, game.gd::resolve_death, game.gd::revive_stock, game.gd::save_state, game.gd::xp_ratio, gear/field_loot.gd::record, hero/contributions.gd::draw (+7 more)

### Community 40 - "hero/season.gd / game.gd [40]"
Cohesion: 0.27
Nodes (15): game.gd::defeat, game.gd::kill_xp, hero/season.gd::activity, hero/season.gd::cap, hero/season.gd::day_key, hero/season.gd::delta_pct, hero/season.gd::fatigue, hero/season.gd::gain_xp (+7 more)

### Community 41 - "src/stage/loadout.gd [41]"
Cohesion: 0.19
Nodes (16): src/stage/loadout.gd::apply_progression, src/stage/loadout.gd::bonus, src/stage/loadout.gd::bonus_drop, src/stage/loadout.gd::coin_bonus, src/stage/loadout.gd::improve, src/stage/loadout.gd::key_of, src/stage/loadout.gd::node, src/stage/loadout.gd::parents (+8 more)

### Community 42 - "game.gd / foe_rules.gd [42]"
Cohesion: 0.18
Nodes (15): foe_rules.gd::domain_radius, game.gd::add_foe, game.gd::base_stats, game.gd::boss_retreat, game.gd::camp_history, game.gd::camp_spot, game.gd::charge_storm, game.gd::in_domain (+7 more)

### Community 43 - "hamlet/transit.gd / hamlet/portal.gdshader [43]"
Cohesion: 0.22
Nodes (12): hamlet/portal.gdshader::fragment, hamlet/portal.gdshader::noise2, hamlet/portal_glow.gdshader::fragment, hamlet/transit.gd::bloom, hamlet/transit.gd::build, hamlet/transit.gd::crown, hamlet/transit.gd::face, hamlet/transit.gd::glyph_atlas (+4 more)

### Community 44 - "gear/field_loot.gd / game.gd [44]"
Cohesion: 0.25
Nodes (13): game.gd::click_object, game.gd::interact, game.gd::near, gear/field_loot.gd::available, gear/field_loot.gd::boss_goal, gear/field_loot.gd::boss_name, gear/field_loot.gd::click, gear/field_loot.gd::entries (+5 more)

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

### Community 49 - "hero/check_hunt.gd / gear/realm_power.gd [49]"
Cohesion: 0.37
Nodes (11): gear/realm_power.gd::apply, gear/realm_power.gd::floor_power, gear/realm_power.gd::total, hero/check_hunt.gd::_initialize, hero/check_hunt.gd::check, hero/check_hunt.gd::check_area, hero/check_hunt.gd::check_boss, hero/check_hunt.gd::check_garden (+3 more)

### Community 50 - "src/stage/loot_service.gd / data/chests.json [50]"
Cohesion: 0.32
Nodes (10): src/stage/loadout.gd::open_many, src/stage/loot_service.gd::_init, src/stage/loot_service.gd::boss_rewards, src/stage/loot_service.gd::chest, src/stage/loot_service.gd::enhance, src/stage/loot_service.gd::flask, src/stage/loot_service.gd::materials, src/stage/loot_service.gd::odds (+2 more)

### Community 51 - "hero/village_law.gd / hero/village_cut.gdshader [51]"
Cohesion: 0.33
Nodes (10): hero/village_cut.gdshader::fragment, hero/village_law.gd::_draw, hero/village_law.gd::anchor, hero/village_law.gd::execution, hero/village_law.gd::locked, hero/village_law.gd::offend, hero/village_law.gd::release, hero/village_law.gd::setup (+2 more)

### Community 52 - "services/economy/src/store.ts [52]"
Cohesion: 0.26
Nodes (11): services/economy/src/store.ts::createCharacter, services/economy/src/store.ts::destination, services/economy/src/store.ts::execute, services/economy/src/store.ts::finishRaid, services/economy/src/store.ts::login, services/economy/src/store.ts::openPool, services/economy/src/store.ts::pack, services/economy/src/store.ts::pay (+3 more)

### Community 53 - "src/stage/companion.gd / data/party.json [53]"
Cohesion: 0.25
Nodes (8): src/stage/companion.gd::awake, src/stage/companion.gd::claim, src/stage/companion.gd::eligible, src/stage/companion.gd::factor, src/stage/companion.gd::passives, src/stage/companion.gd::power, src/stage/companion.gd::status, src/stage/companion.gd::unlocked

### Community 54 - "hamlet/scenery.gd / hamlet/scenery.gdshader [54]"
Cohesion: 0.29
Nodes (9): hamlet/scenery.gd::_draw, hamlet/scenery.gd::_init, hamlet/scenery.gd::build, hamlet/scenery.gd::contact_shadow, hamlet/scenery.gd::paint, hamlet/scenery.gd::place, hamlet/scenery.gd::weather, hamlet/scenery.gdshader::fragment (+1 more)

### Community 55 - "hero/titles.gd [55]"
Cohesion: 0.31
Nodes (10): hero/titles.gd::badge, hero/titles.gd::choose, hero/titles.gd::current, hero/titles.gd::draw, hero/titles.gd::level_ink, hero/titles.gd::moon_title, hero/titles.gd::progress, hero/titles.gd::realm_ink (+2 more)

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

### Community 60 - "game.gd / hero/pilgrimage.gd [60]"
Cohesion: 0.36
Nodes (8): game.gd::access_zone, game.gd::dangerous, game.gd::gate_hint, game.gd::route_to, game.gd::threat, game.gd::travel, game.gd::use_waypoint, hero/pilgrimage.gd::lock_hint

### Community 61 - "âm.gd / game.gd [61]"
Cohesion: 0.46
Nodes (7): game.gd::tick_root_roll, âm.gd::_process, âm.gd::_ready, âm.gd::attack, âm.gd::gain, âm.gd::play, âm.gd::synth

### Community 62 - "services/economy/src/party.ts [62]"
Cohesion: 0.40
Nodes (5): services/economy/src/party.ts::eligible, services/economy/src/party.ts::encounter, services/economy/src/party.ts::marked, services/economy/src/party.ts::seal, services/economy/src/party.ts::split

### Community 63 - "tests/online/balance.mjs [63]"
Cohesion: 0.53
Nodes (5): tests/online/balance.mjs::award, tests/online/balance.mjs::check, tests/online/balance.mjs::forge, tests/online/balance.mjs::mobMicro, tests/online/balance.mjs::need

### Community 64 - "hero/check_console.gd [64]"
Cohesion: 0.60
Nodes (4): hero/check_console.gd::_initialize, hero/check_console.gd::check, hero/check_console.gd::key, hero/check_console.gd::run

### Community 65 - "hero/check_expansion.gd [65]"
Cohesion: 0.70
Nodes (4): hero/check_expansion.gd::_initialize, hero/check_expansion.gd::check, hero/check_expansion.gd::check_wilds, hero/check_expansion.gd::run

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

### Community 73 - "hero/check_recall.gd [73]"
Cohesion: 1.00
Nodes (3): hero/check_recall.gd::key, hero/check_recall.gd::tap, hero/check_recall.gd::verify

### Community 74 - "hero/test_xich_uyen.gd [74]"
Cohesion: 0.50
Nodes (3): hero/test_xich_uyen.gd::_initialize, hero/test_xich_uyen.gd::on_key, hero/test_xich_uyen.gd::run

## Knowledge Gaps
- **226 isolated node(s):** `actors.gd::beast_pose_key`, `addons/effekseer/plugin.gd::_exit_tree`, `addons/effekseer/plugin.gd::_handles`, `addons/effekseer/plugin.gd::_edit`, `addons/effekseer/plugin.gd::_clear` (+221 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 263 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **24 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `hamlet/vankhe.gd::actor_point` connect `hamlet/vankhe.gd [29]` to `hamlet/transit.gd / hamlet/portal.gdshader [43]`?**
  _High betweenness centrality (0.001) - this node is a cross-community bridge._
- **Are the 23 inferred relationships involving `game.gd::_process` (e.g. with `gear/field_loot.gd::tick` and `gear/progress.gd::tick`) actually correct?**
  _`game.gd::_process` has 23 INFERRED edges - model-reasoned connections that need verification._
- **What connects `actors.gd::beast_pose_key`, `addons/effekseer/plugin.gd::_exit_tree`, `addons/effekseer/plugin.gd::_handles` to the rest of the system?**
  _226 weakly-connected nodes found - possible missing edges._
- **Should `hamlet/forbidden.gd / zones.gd [0]` be split into smaller, more focused modules?**
  _Cohesion score 0.05553923009109609 - nodes in this community are weakly interconnected._
- **Are the 12 inferred relationships involving `game.gd::_input` (e.g. with `gear/progress.gd::cast` and `hero/awakening.gd::handle`) actually correct?**
  _`game.gd::_input` has 12 INFERRED edges - model-reasoned connections that need verification._
- **Should `hud.gd / hero/atlas.gd [1]` be split into smaller, more focused modules?**
  _Cohesion score 0.06759259259259259 - nodes in this community are weakly interconnected._
- **Are the 17 inferred relationships involving `game.gd::change_zone` (e.g. with `hero/awakening.gd::finish` and `hero/divine.gd::clear`) actually correct?**
  _`game.gd::change_zone` has 17 INFERRED edges - model-reasoned connections that need verification._