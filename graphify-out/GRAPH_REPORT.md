# Graph Report - thiên nghịch  (2026-12-21)

## Corpus Check
- 159 files · ~84,943 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1630 nodes · 3955 edges · 72 communities (62 shown, 10 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 295 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- hero/entry.gd / hero/awakening.gd [0]
- gear/treasury.gd / codex_rules.gd [1]
- actors.gd / hero/cultivation_panel.gd [2]
- hero/van_tri.gd / hero/test_van_tri.gd [3]
- shock/spirit_fx.gd / shock/sunder_fx.gd [4]
- gear/canopy.gd / shock/formation.gd [5]
- hamlet/builder.gd / hamlet/architecture.gd [6]
- hud.gd / shock/combat_numbers.gd [7]
- gear/inventory.gd / gear/tiles.gd [8]
- hero/linh_thu.gd / shock/shatter.gd [9]
- src/stage/journey.gd / data/aurora.json [10]
- hero/cultivation.gd / hero/check_initiation.gd [11]
- hamlet/vault.gd / hamlet/arena_art.gd [12]
- hamlet/outlands.gd / hamlet/bamboo_grove.gd [13]
- src/stage/loadout.gd / data/canopy.json [14]
- addons/effekseer/src/EffekseerEffectInspector.gd / addons/effekseer/src/EffekseerEffectInspectorPlugin.gd [15]
- game.gd / foe_rules.gd [16]
- shock/tempest.gd / shock/ward.gdshader [17]
- hero/estate.gd [18]
- hero/relic_art.gd / hero/relics.gd [19]
- hamlet/garden.gd / hamlet/east.gd [20]
- hamlet/vankhe.gd / hamlet/forage.gd [21]
- hero/quy_battle.gd / foe_rules.gd [22]
- gear/draw_relics.cjs [23]
- hero/console.gd [24]
- game.gd / gear/field_loot.gd [25]
- zones.gd / hamlet/layout.gd [26]
- gear/progress.gd / src/stage/loadout.gd [27]
- game.gd / hero/cultivation.gd [28]
- addons/effekseer/src/EffekseerSound.gd / hero/kitten.gd [29]
- src/stage/loadout.gd / gear/progress.gd [30]
- sky.gd / hamlet/wildflowers.gd [31]
- hero/main_story.gd [32]
- src/stage/journal.gd / src/stage/loadout.gd [33]
- world.gd / hamlet/transit.gd [34]
- gear/field_loot.gd / game.gd [35]
- hamlet/transit.gd / hamlet/portal.gdshader [36]
- addons/effekseer/plugin.gd [37]
- addons/effekseer/src/EffekseerEditorMenu.gd [38]
- addons/effekseer/src/EffekseerEffectImportPlugin.gd [39]
- addons/effekseer/src/EffekseerResourceImportPlugin.gd [40]
- hero/check_hunt.gd / gear/realm_power.gd [41]
- hero/village_law.gd / hero/village_cut.gdshader [42]
- src/stage/loot_service.gd / data/chests.json [43]
- âm.gd / game.gd [44]
- game.gd / hero/linh_thu.gd [45]
- src/stage/loadout.gd / gear/progress.gd [46]
- src/stage/loadout.gd [47]
- src/stage/companion.gd / data/party.json [48]
- hero/titles.gd [49]
- hero/contributions.gd / game.gd [50]
- hero/companion.gd [51]
- shock/quy_fx.gd [52]
- hero/test_beasts.gd / TEST Linh Thu.cmd [53]
- hero/check_console.gd [54]
- hero/check_expansion.gd [55]
- hero/test_trial.gd / TEST Do Kiep.cmd [56]
- hero/test_market.gd / TEST Kho Do.cmd [57]
- hero/test_judgment.gd / TEST Tram Hon.cmd [58]
- addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd [59]
- hero/check_cultivation.gd [60]
- hero/check_market.gd [61]
- hero/check_story.gd [62]
- hero/test_xich_uyen.gd [63]
- shock/electric.gd [64]
- hamlet/fracture.gd [65]
- hero/test_cultivation.gd [66]
- pet_bench.gd [67]
- hero/check_arena_scenery.gd [68]

## God Nodes (most connected - your core abstractions)
1. `game.gd::_input` - 32 edges
2. `game.gd::_process` - 30 edges
3. `hero/van_tri.gd::poly` - 26 edges
4. `game.gd::defeat` - 25 edges
5. `game.gd::change_zone` - 24 edges
6. `hero/van_tri.gd::line` - 24 edges
7. `game.gd::say` - 23 edges
8. `game.gd::cast` - 23 edges
9. `hero/van_tri.gd::orb` - 23 edges
10. `âm.gd::play` - 23 edges

## Surprising Connections (you probably didn't know these)
- `game.gd::save_state` --calls--> `gear/field_loot.gd::record`  [INFERRED]
  game.gd → gear/field_loot.gd
- `game.gd::save_state` --calls--> `hero/cultivation.gd::serialize`  [INFERRED]
  game.gd → hero/cultivation.gd
- `game.gd::save_state` --calls--> `hero/estate.gd::record`  [INFERRED]
  game.gd → hero/estate.gd
- `game.gd::save_state` --calls--> `hero/linh_thu.gd::save`  [INFERRED]
  game.gd → hero/linh_thu.gd
- `game.gd::save_state` --calls--> `hero/village_law.gd::record`  [INFERRED]
  game.gd → hero/village_law.gd

## Import Cycles
- None detected.

## Communities (72 total, 10 thin omitted)

### Community 0 - "hero/entry.gd / hero/awakening.gd [0]"
Cohesion: 0.06
Nodes (67): hero/awakening.gd::_init, hero/awakening.gd::draw_front, hero/awakening.gd::draw_overlay, hero/awakening.gd::draw_scenery, hero/awakening.gd::finish, hero/awakening.gd::halo, hero/awakening.gd::handle, hero/awakening.gd::lotus (+59 more)

### Community 1 - "gear/treasury.gd / codex_rules.gd [1]"
Cohesion: 0.06
Nodes (58): codex_rules.gd::apply_fields, codex_rules.gd::commit, codex_rules.gd::commit_locked, codex_rules.gd::decode, codex_rules.gd::get_row, codex_rules.gd::history, codex_rules.gd::history_path, codex_rules.gd::names (+50 more)

### Community 2 - "actors.gd / hero/cultivation_panel.gd [2]"
Cohesion: 0.06
Nodes (54): actors.gd::_draw, actors.gd::beast_pose_key, actors.gd::beast_rig, actors.gd::disc, actors.gd::draw_beast_aura, actors.gd::flap_wing, actors.gd::human, actors.gd::is_creep (+46 more)

### Community 3 - "hero/van_tri.gd / hero/test_van_tri.gd [3]"
Cohesion: 0.12
Nodes (59): hero/test_van_tri.gd::_initialize, hero/test_van_tri.gd::cards, hero/test_van_tri.gd::demo, hero/test_van_tri.gd::keys, hero/test_van_tri.gd::show_gallery, hero/van_tri.gd::_draw, hero/van_tri.gd::apply_spine, hero/van_tri.gd::axial_boot (+51 more)

### Community 4 - "shock/spirit_fx.gd / shock/sunder_fx.gd [4]"
Cohesion: 0.08
Nodes (48): shock/dragon_drill.gdshader::fragment, shock/dragon_drill.gdshader::vertex, shock/eclipse.gdshader::fragment, shock/pet_particles.gd::_process, shock/pet_particles.gd::_ready, shock/pet_particles.gd::burst, shock/pet_particles.gd::clear, shock/pet_particles.gd::refresh (+40 more)

### Community 5 - "gear/canopy.gd / shock/formation.gd [5]"
Cohesion: 0.07
Nodes (49): gear/canopy.gd::background, gear/canopy.gd::card, gear/canopy.gd::details, gear/canopy.gd::draw, gear/canopy.gd::glyph, gear/canopy.gd::icon, gear/canopy.gd::level, gear/canopy.gd::name_of (+41 more)

### Community 6 - "hamlet/builder.gd / hamlet/architecture.gd [6]"
Cohesion: 0.07
Nodes (48): hamlet/architecture.gd::boat, hamlet/architecture.gd::bunting, hamlet/architecture.gd::eave, hamlet/architecture.gd::fence, hamlet/architecture.gd::garlands, hamlet/architecture.gd::hall, hamlet/architecture.gd::inscribe, hamlet/architecture.gd::lantern (+40 more)

### Community 7 - "hud.gd / shock/combat_numbers.gd [7]"
Cohesion: 0.12
Nodes (49): hud.gd::_draw, hud.gd::_init, hud.gd::add, hud.gd::aim_hint, hud.gd::aim_ring, hud.gd::bar, hud.gd::blocks_target, hud.gd::boss_bar (+41 more)

### Community 8 - "gear/inventory.gd / gear/tiles.gd [8]"
Cohesion: 0.13
Nodes (43): gear/field_loot.gd::draw, gear/inventory.gd::_init, gear/inventory.gd::attributes, gear/inventory.gd::bag, gear/inventory.gd::btn, gear/inventory.gd::compare_tip, gear/inventory.gd::draw, gear/inventory.gd::elevate (+35 more)

### Community 9 - "hero/linh_thu.gd / shock/shatter.gd [9]"
Cohesion: 0.10
Nodes (44): hero/linh_thu.gd::act, hero/linh_thu.gd::ai, hero/linh_thu.gd::airborne, hero/linh_thu.gd::available, hero/linh_thu.gd::burst, hero/linh_thu.gd::can_cast, hero/linh_thu.gd::choose_foe, hero/linh_thu.gd::confirm (+36 more)

### Community 10 - "src/stage/journey.gd / data/aurora.json [10]"
Cohesion: 0.09
Nodes (39): gear/progress.gd::raw_stats, src/stage/journey.gd::allowance, src/stage/journey.gd::announce, src/stage/journey.gd::apply, src/stage/journey.gd::attack_scale, src/stage/journey.gd::base_goal, src/stage/journey.gd::boss_coins, src/stage/journey.gd::build (+31 more)

### Community 11 - "hero/cultivation.gd / hero/check_initiation.gd [11]"
Cohesion: 0.10
Nodes (39): hero/check_initiation.gd::_initialize, hero/check_initiation.gd::check, hero/check_initiation.gd::check_estate, hero/check_initiation.gd::run, hero/cultivation.gd::act, hero/cultivation.gd::active_root, hero/cultivation.gd::apply_stats, hero/cultivation.gd::ascend (+31 more)

### Community 12 - "hamlet/vault.gd / hamlet/arena_art.gd [12]"
Cohesion: 0.08
Nodes (35): hamlet/arena_art.gd::bone, hamlet/arena_art.gd::build, hamlet/arena_art.gd::caldera, hamlet/arena_art.gd::ground, hamlet/arena_art.gd::ossuary, hamlet/arena_art.gd::shadow, hamlet/arena_art.gd::skull, hamlet/arena_art.gd::spire (+27 more)

### Community 13 - "hamlet/outlands.gd / hamlet/bamboo_grove.gd [13]"
Cohesion: 0.13
Nodes (40): hamlet/bamboo_grove.gd::clump, hamlet/bamboo_grove.gd::plant, hamlet/bamboo_grove.gd::stroke, hamlet/bamboo_grove.gd::texture, hamlet/outlands.gd::add_route, hamlet/outlands.gd::ancient_site, hamlet/outlands.gd::autumn_banks, hamlet/outlands.gd::bridge_lift (+32 more)

### Community 14 - "src/stage/loadout.gd / data/canopy.json [14]"
Cohesion: 0.09
Nodes (36): src/stage/loadout.gd::_init, src/stage/loadout.gd::access, src/stage/loadout.gd::available, src/stage/loadout.gd::awaken, src/stage/loadout.gd::base, src/stage/loadout.gd::buy_skin, src/stage/loadout.gd::check_day, src/stage/loadout.gd::compatible (+28 more)

### Community 15 - "addons/effekseer/src/EffekseerEffectInspector.gd / addons/effekseer/src/EffekseerEffectInspectorPlugin.gd [15]"
Cohesion: 0.10
Nodes (33): addons/effekseer/res/EffekseerEffectInspector2D.gdshader::fragment, addons/effekseer/res/EffekseerEffectInspector2D.gdshader::vertex, addons/effekseer/res/EffekseerEffectInspector3D.gdshader::fragment, addons/effekseer/res/EffekseerEffectInspector3D.gdshader::vertex, addons/effekseer/src/EffekseerEffectInspector.gd::_input_2d, addons/effekseer/src/EffekseerEffectInspector.gd::_input_3d, addons/effekseer/src/EffekseerEffectInspector.gd::_is_effect_playing, addons/effekseer/src/EffekseerEffectInspector.gd::_make_grid_mesh_2d (+25 more)

### Community 16 - "game.gd / foe_rules.gd [16]"
Cohesion: 0.13
Nodes (37): foe_rules.gd::domain_radius, game.gd::access_zone, game.gd::add_foe, game.gd::base_stats, game.gd::boss_retreat, game.gd::boss_unlocked, game.gd::burst, game.gd::camp_history (+29 more)

### Community 17 - "shock/tempest.gd / shock/ward.gdshader [17]"
Cohesion: 0.13
Nodes (31): hamlet/sunburst.gdshader::fragment, hamlet/sunburst.gdshader::hash1, hamlet/sunburst.gdshader::rays, hud.gd::_ready, shock/judgment.gdshader::fragment, shock/monsoon.gdshader::fragment, shock/monsoon.gdshader::mass, shock/seal_depth.gdshader::fragment (+23 more)

### Community 18 - "hero/estate.gd [18]"
Cohesion: 0.12
Nodes (36): hero/estate.gd::advance_day, hero/estate.gd::build, hero/estate.gd::calendar, hero/estate.gd::clock_text, hero/estate.gd::command, hero/estate.gd::companions, hero/estate.gd::consume_kind, hero/estate.gd::darkness (+28 more)

### Community 19 - "hero/relic_art.gd / hero/relics.gd [19]"
Cohesion: 0.12
Nodes (32): hero/relic_art.gd::element, hero/relic_art.gd::forge, hero/relic_art.gd::gem, hero/relic_art.gd::gradient, hero/relic_art.gd::grip, hero/relic_art.gd::paint, hero/relic_art.gd::pair, hero/relic_art.gd::path (+24 more)

### Community 20 - "hamlet/garden.gd / hamlet/east.gd [20]"
Cohesion: 0.15
Nodes (30): hamlet/east.gd::drill_field, hamlet/east.gd::east_district, hamlet/east.gd::east_sign, hamlet/east.gd::notice_board, hamlet/east.gd::plaque, hamlet/east.gd::shops, hamlet/east.gd::street_cart, hamlet/east.gd::village_gate (+22 more)

### Community 21 - "hamlet/vankhe.gd / hamlet/forage.gd [21]"
Cohesion: 0.12
Nodes (30): hamlet/forage.gd::build, hamlet/forage.gd::lotus, hamlet/forage.gd::quartz, hamlet/vankhe.gd::_exit_tree, hamlet/vankhe.gd::actor_point, hamlet/vankhe.gd::backdrop, hamlet/vankhe.gd::billboard, hamlet/vankhe.gd::boss_floor (+22 more)

### Community 22 - "hero/quy_battle.gd / foe_rules.gd [22]"
Cohesion: 0.14
Nodes (30): foe_rules.gd::next_enabled, foe_rules.gd::skill, hero/quy_battle.gd::_init, hero/quy_battle.gd::add_spike, hero/quy_battle.gd::advance, hero/quy_battle.gd::arm, hero/quy_battle.gd::cancel_cast, hero/quy_battle.gd::displace (+22 more)

### Community 23 - "gear/draw_relics.cjs [23]"
Cohesion: 0.21
Nodes (30): gear/draw_relics.cjs::arc, gear/draw_relics.cjs::be, gear/draw_relics.cjs::both, gear/draw_relics.cjs::chunk, gear/draw_relics.cjs::cord, gear/draw_relics.cjs::disc, gear/draw_relics.cjs::flame, gear/draw_relics.cjs::gear (+22 more)

### Community 24 - "hero/console.gd [24]"
Cohesion: 0.17
Nodes (28): hero/console.gd::apply_fields, hero/console.gd::apply_power, hero/console.gd::apply_stats, hero/console.gd::begin, hero/console.gd::button, hero/console.gd::clear_stats, hero/console.gd::close, hero/console.gd::edit (+20 more)

### Community 25 - "game.gd / gear/field_loot.gd [25]"
Cohesion: 0.15
Nodes (28): game.gd::_process, game.gd::_ready, game.gd::advance, game.gd::apply_settings, game.gd::begin_root_roll, game.gd::camera_point, game.gd::camp_kill, game.gd::change_zone (+20 more)

### Community 26 - "zones.gd / hamlet/layout.gd [26]"
Cohesion: 0.18
Nodes (23): hamlet/layout.gd::arch_height, hamlet/layout.gd::bank, hamlet/layout.gd::bed, hamlet/layout.gd::blocked, hamlet/layout.gd::bridge, hamlet/layout.gd::height_at, hamlet/layout.gd::point, hamlet/layout.gd::rise (+15 more)

### Community 27 - "gear/progress.gd / src/stage/loadout.gd [27]"
Cohesion: 0.16
Nodes (22): gear/progress.gd::art_name, gear/progress.gd::base_spell, gear/progress.gd::can_study, gear/progress.gd::cast, gear/progress.gd::cost, gear/progress.gd::drink, gear/progress.gd::fee, gear/progress.gd::impact (+14 more)

### Community 28 - "game.gd / hero/cultivation.gd [28]"
Cohesion: 0.17
Nodes (24): game.gd::_input, game.gd::accept, game.gd::airborne, game.gd::begin_aim, game.gd::cancel_aim, game.gd::casting, game.gd::change_height, game.gd::confirm_aim (+16 more)

### Community 29 - "addons/effekseer/src/EffekseerSound.gd / hero/kitten.gd [29]"
Cohesion: 0.10
Nodes (16): addons/effekseer/src/EffekseerSound.gd::_player_finished, addons/effekseer/src/EffekseerSound.gd::check_playing, addons/effekseer/src/EffekseerSound.gd::check_playing_tag, addons/effekseer/src/EffekseerSound.gd::load_sound, addons/effekseer/src/EffekseerSound.gd::pause, addons/effekseer/src/EffekseerSound.gd::pause_tag, addons/effekseer/src/EffekseerSound.gd::play, addons/effekseer/src/EffekseerSound.gd::stop (+8 more)

### Community 30 - "src/stage/loadout.gd / gear/progress.gd [30]"
Cohesion: 0.20
Nodes (23): gear/progress.gd::calculate_stats, gear/progress.gd::compare, gear/progress.gd::quick_equip, src/stage/loadout.gd::affixes, src/stage/loadout.gd::apply_progression, src/stage/loadout.gd::change_class, src/stage/loadout.gd::clear_forge, src/stage/loadout.gd::factor (+15 more)

### Community 31 - "sky.gd / hamlet/wildflowers.gd [31]"
Cohesion: 0.18
Nodes (19): hamlet/wildflowers.gd::flourish, hamlet/wildflowers.gd::flower, hamlet/wildflowers.gd::open_ground, hamlet/wildflowers.gd::plant, hamlet/wildflowers.gd::populate, hamlet/wildflowers.gd::prepare, hamlet/wildflowers.gd::torch, hero/check_claw.gd::_initialize (+11 more)

### Community 32 - "hero/main_story.gd [32]"
Cohesion: 0.26
Nodes (20): hero/main_story.gd::_init, hero/main_story.gd::amount, hero/main_story.gd::command, hero/main_story.gd::defeated, hero/main_story.gd::draw, hero/main_story.gd::duel_site, hero/main_story.gd::event, hero/main_story.gd::goal (+12 more)

### Community 33 - "src/stage/journal.gd / src/stage/loadout.gd [33]"
Cohesion: 0.20
Nodes (15): src/stage/journal.gd::chance, src/stage/journal.gd::claim, src/stage/journal.gd::claimed, src/stage/journal.gd::eligible, src/stage/journal.gd::enhance, src/stage/journal.gd::growth, src/stage/journal.gd::lines, src/stage/journal.gd::multiplier (+7 more)

### Community 34 - "world.gd / hamlet/transit.gd [34]"
Cohesion: 0.17
Nodes (16): hamlet/transit.gd::sync, world.gd::_draw, world.gd::_exit_tree, world.gd::_ready, world.gd::build_portals, world.gd::circle, world.gd::effect_origin, world.gd::grazer (+8 more)

### Community 35 - "gear/field_loot.gd / game.gd [35]"
Cohesion: 0.23
Nodes (14): game.gd::click_object, game.gd::interact, game.gd::near, gear/field_loot.gd::available, gear/field_loot.gd::boss_goal, gear/field_loot.gd::boss_name, gear/field_loot.gd::click, gear/field_loot.gd::entries (+6 more)

### Community 36 - "hamlet/transit.gd / hamlet/portal.gdshader [36]"
Cohesion: 0.22
Nodes (12): hamlet/portal.gdshader::fragment, hamlet/portal.gdshader::noise2, hamlet/portal_glow.gdshader::fragment, hamlet/transit.gd::bloom, hamlet/transit.gd::build, hamlet/transit.gd::crown, hamlet/transit.gd::face, hamlet/transit.gd::glyph_atlas (+4 more)

### Community 37 - "addons/effekseer/plugin.gd [37]"
Cohesion: 0.22
Nodes (12): addons/effekseer/plugin.gd::_clear, addons/effekseer/plugin.gd::_disable_plugin, addons/effekseer/plugin.gd::_edit, addons/effekseer/plugin.gd::_enter_tree, addons/effekseer/plugin.gd::_exit_tree, addons/effekseer/plugin.gd::_handles, addons/effekseer/plugin.gd::_make_visible, addons/effekseer/plugin.gd::add_editor_setting (+4 more)

### Community 38 - "addons/effekseer/src/EffekseerEditorMenu.gd [38]"
Cohesion: 0.22
Nodes (12): addons/effekseer/src/EffekseerEditorMenu.gd::_enter_tree, addons/effekseer/src/EffekseerEditorMenu.gd::_exit_tree, addons/effekseer/src/EffekseerEditorMenu.gd::_find_viewports, addons/effekseer/src/EffekseerEditorMenu.gd::_on_editor_play_button_pressed, addons/effekseer/src/EffekseerEditorMenu.gd::_process, addons/effekseer/src/EffekseerEditorMenu.gd::_set_editor_play_button_state, addons/effekseer/src/EffekseerEditorMenu.gd::_update_editor_play_button_state, addons/effekseer/src/EffekseerEditorMenu.gd::clear (+4 more)

### Community 39 - "addons/effekseer/src/EffekseerEffectImportPlugin.gd [39]"
Cohesion: 0.17
Nodes (12): addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_import_options, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_import_order, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_importer_name, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_option_visibility, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_preset_count, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_preset_name, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_priority, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_recognized_extensions (+4 more)

### Community 40 - "addons/effekseer/src/EffekseerResourceImportPlugin.gd [40]"
Cohesion: 0.17
Nodes (12): addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_import_options, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_import_order, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_importer_name, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_option_visibility, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_preset_count, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_preset_name, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_priority, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_recognized_extensions (+4 more)

### Community 41 - "hero/check_hunt.gd / gear/realm_power.gd [41]"
Cohesion: 0.37
Nodes (11): gear/realm_power.gd::apply, gear/realm_power.gd::floor_power, gear/realm_power.gd::total, hero/check_hunt.gd::_initialize, hero/check_hunt.gd::check, hero/check_hunt.gd::check_area, hero/check_hunt.gd::check_boss, hero/check_hunt.gd::check_garden (+3 more)

### Community 42 - "hero/village_law.gd / hero/village_cut.gdshader [42]"
Cohesion: 0.29
Nodes (11): hero/village_cut.gdshader::fragment, hero/village_law.gd::_draw, hero/village_law.gd::anchor, hero/village_law.gd::execution, hero/village_law.gd::locked, hero/village_law.gd::offend, hero/village_law.gd::record, hero/village_law.gd::release (+3 more)

### Community 43 - "src/stage/loot_service.gd / data/chests.json [43]"
Cohesion: 0.32
Nodes (10): src/stage/loadout.gd::open_many, src/stage/loot_service.gd::_init, src/stage/loot_service.gd::boss_rewards, src/stage/loot_service.gd::chest, src/stage/loot_service.gd::enhance, src/stage/loot_service.gd::flask, src/stage/loot_service.gd::materials, src/stage/loot_service.gd::odds (+2 more)

### Community 44 - "âm.gd / game.gd [44]"
Cohesion: 0.26
Nodes (11): game.gd::dangerous, game.gd::gate_hint, game.gd::threat, game.gd::tick_root_roll, game.gd::travel, âm.gd::_process, âm.gd::_ready, âm.gd::attack (+3 more)

### Community 45 - "game.gd / hero/linh_thu.gd [45]"
Cohesion: 0.36
Nodes (12): game.gd::defense_power, game.gd::elite_hit, game.gd::enemy_element, game.gd::enemy_scale, game.gd::foe_hit, game.gd::hurt, game.gd::tick_shots, gear/progress.gd::resist (+4 more)

### Community 46 - "src/stage/loadout.gd / gear/progress.gd [46]"
Cohesion: 0.24
Nodes (12): gear/progress.gd::collect, src/stage/loadout.gd::add, src/stage/loadout.gd::can_fuse, src/stage/loadout.gd::count, src/stage/loadout.gd::forge, src/stage/loadout.gd::forge_code, src/stage/loadout.gd::forge_fee, src/stage/loadout.gd::pickup (+4 more)

### Community 47 - "src/stage/loadout.gd [47]"
Cohesion: 0.26
Nodes (12): src/stage/loadout.gd::bonus, src/stage/loadout.gd::bonus_drop, src/stage/loadout.gd::coin_bonus, src/stage/loadout.gd::improve, src/stage/loadout.gd::key_of, src/stage/loadout.gd::node, src/stage/loadout.gd::parents, src/stage/loadout.gd::rank (+4 more)

### Community 48 - "src/stage/companion.gd / data/party.json [48]"
Cohesion: 0.25
Nodes (8): src/stage/companion.gd::awake, src/stage/companion.gd::claim, src/stage/companion.gd::eligible, src/stage/companion.gd::factor, src/stage/companion.gd::passives, src/stage/companion.gd::power, src/stage/companion.gd::status, src/stage/companion.gd::unlocked

### Community 49 - "hero/titles.gd [49]"
Cohesion: 0.31
Nodes (10): hero/titles.gd::badge, hero/titles.gd::choose, hero/titles.gd::current, hero/titles.gd::draw, hero/titles.gd::level_ink, hero/titles.gd::moon_title, hero/titles.gd::progress, hero/titles.gd::realm_ink (+2 more)

### Community 50 - "hero/contributions.gd / game.gd [50]"
Cohesion: 0.28
Nodes (8): game.gd::_notification, game.gd::cancel_spell_target, game.gd::close_game, hero/contributions.gd::draw, hero/contributions.gd::hit, hero/contributions.gd::owner, hero/contributions.gd::release, hero/contributions.gd::top

### Community 51 - "hero/companion.gd [51]"
Cohesion: 0.42
Nodes (8): hero/companion.gd::_draw, hero/companion.gd::_ready, hero/companion.gd::joint, hero/companion.gd::light, hero/companion.gd::piece, hero/companion.gd::serpent, hero/companion.gd::spine, hero/companion.gd::wisp

### Community 52 - "shock/quy_fx.gd [52]"
Cohesion: 0.67
Nodes (8): shock/quy_fx.gd::_draw, shock/quy_fx.gd::arc_at, shock/quy_fx.gd::beam, shock/quy_fx.gd::light, shock/quy_fx.gd::motes, shock/quy_fx.gd::scorch, shock/quy_fx.gd::shockwave, shock/quy_fx.gd::treasures

### Community 53 - "hero/test_beasts.gd / TEST Linh Thu.cmd [53]"
Cohesion: 0.39
Nodes (6): hero/test_beasts.gd::_initialize, hero/test_beasts.gd::cards, hero/test_beasts.gd::controls, hero/test_beasts.gd::run, hero/test_beasts.gd::show_cards, hero/test_beasts.gd::visit

### Community 54 - "hero/check_console.gd [54]"
Cohesion: 0.60
Nodes (4): hero/check_console.gd::_initialize, hero/check_console.gd::check, hero/check_console.gd::key, hero/check_console.gd::run

### Community 55 - "hero/check_expansion.gd [55]"
Cohesion: 0.70
Nodes (4): hero/check_expansion.gd::_initialize, hero/check_expansion.gd::check, hero/check_expansion.gd::check_wilds, hero/check_expansion.gd::run

### Community 59 - "addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd [59]"
Cohesion: 0.50
Nodes (3): addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd::_get_gizmo_name, addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd::_has_gizmo, addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd::_redraw

### Community 60 - "hero/check_cultivation.gd [60]"
Cohesion: 0.67
Nodes (3): hero/check_cultivation.gd::_initialize, hero/check_cultivation.gd::check, hero/check_cultivation.gd::run

### Community 61 - "hero/check_market.gd [61]"
Cohesion: 0.67
Nodes (3): hero/check_market.gd::_initialize, hero/check_market.gd::check, hero/check_market.gd::run

### Community 62 - "hero/check_story.gd [62]"
Cohesion: 0.67
Nodes (3): hero/check_story.gd::_initialize, hero/check_story.gd::check, hero/check_story.gd::run

### Community 63 - "hero/test_xich_uyen.gd [63]"
Cohesion: 0.50
Nodes (3): hero/test_xich_uyen.gd::_initialize, hero/test_xich_uyen.gd::on_key, hero/test_xich_uyen.gd::run

### Community 64 - "shock/electric.gd [64]"
Cohesion: 0.67
Nodes (3): shock/electric.gd::_draw, shock/electric.gd::_ready, shock/electric.gd::sheet

## Knowledge Gaps
- **179 isolated node(s):** `actors.gd::beast_pose_key`, `addons/effekseer/plugin.gd::_exit_tree`, `addons/effekseer/plugin.gd::_handles`, `addons/effekseer/plugin.gd::_edit`, `addons/effekseer/plugin.gd::_clear` (+174 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 204 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **10 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `game.gd::change_zone` connect `game.gd / gear/field_loot.gd [25]` to `hero/entry.gd / hero/awakening.gd [0]`, `actors.gd / hero/cultivation_panel.gd [2]`, `gear/canopy.gd / shock/formation.gd [5]`, `hero/linh_thu.gd / shock/shatter.gd [9]`, `game.gd / foe_rules.gd [16]`, `shock/tempest.gd / shock/ward.gdshader [17]`, `hero/estate.gd [18]`, `world.gd / hamlet/transit.gd [34]`, `hero/village_law.gd / hero/village_cut.gdshader [42]`, `game.gd / hero/linh_thu.gd [45]`?**
  _High betweenness centrality (0.003) - this node is a cross-community bridge._
- **Are the 11 inferred relationships involving `game.gd::_input` (e.g. with `gear/progress.gd::cast` and `hero/awakening.gd::handle`) actually correct?**
  _`game.gd::_input` has 11 INFERRED edges - model-reasoned connections that need verification._
- **What connects `actors.gd::beast_pose_key`, `addons/effekseer/plugin.gd::_exit_tree`, `addons/effekseer/plugin.gd::_handles` to the rest of the system?**
  _179 weakly-connected nodes found - possible missing edges._
- **Should `hero/entry.gd / hero/awakening.gd [0]` be split into smaller, more focused modules?**
  _Cohesion score 0.06237424547283702 - nodes in this community are weakly interconnected._
- **Why does `world.gd::setup` connect `world.gd / hamlet/transit.gd [34]` to `hamlet/outlands.gd / hamlet/bamboo_grove.gd [13]`, `hamlet/vankhe.gd / hamlet/forage.gd [21]`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Are the 19 inferred relationships involving `game.gd::_process` (e.g. with `gear/field_loot.gd::tick` and `gear/progress.gd::tick`) actually correct?**
  _`game.gd::_process` has 19 INFERRED edges - model-reasoned connections that need verification._
- **Should `gear/treasury.gd / codex_rules.gd [1]` be split into smaller, more focused modules?**
  _Cohesion score 0.061057692307692306 - nodes in this community are weakly interconnected._