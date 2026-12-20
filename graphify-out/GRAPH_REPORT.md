# Graph Report - thiên nghịch  (2026-12-20)

## Corpus Check
- 132 files · ~70,573 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1324 nodes · 3268 edges · 59 communities (51 shown, 8 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 232 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- game.gd / hero/village_law.gd [0]
- actors.gd / hero/son_quy.gd [1]
- hero/van_tri.gd [2]
- hud.gd / hero/cultivation_panel.gd [3]
- hamlet/outlands.gd / hamlet/vault.gd [4]
- gear/inventory.gd / gear/tiles.gd [5]
- src/stage/journey.gd / data/aurora.json [6]
- hero/linh_thu.gd / shock/shatter.gd [7]
- shock/tempest.gd / shock/inscription.gd [8]
- hero/estate.gd / game.gd [9]
- hamlet/vankhe.gd / hero/companion.gd [10]
- shock/spirit_fx.gd / shock/pet_particles.gd [11]
- addons/effekseer/src/EffekseerEffectInspector.gd / addons/effekseer/src/EffekseerEffectInspectorPlugin.gd [12]
- src/stage/loadout.gd / data/canopy.json [13]
- world.gd / shock/quy_fx.gd [14]
- hero/quy_battle.gd / shock/sunder.gd [15]
- hamlet/garden.gd / hamlet/architecture.gd [16]
- hero/cultivation.gd / data/cultivation.json [17]
- gear/draw_relics.cjs [18]
- hamlet/builder.gd / hamlet/surface.gdshader [19]
- hero/console.gd [20]
- shock/formation.gd / hamlet/crater.gd [21]
- gear/treasury.gd / data/treasury.json [22]
- zones.gd / hamlet/layout.gd [23]
- hero/main_story.gd [24]
- gear/progress.gd / src/stage/loadout.gd [25]
- hero/check_story.gd / hero/test_xich_uyen.gd [26]
- src/stage/loadout.gd / gear/progress.gd [27]
- shock/sunder_fx.gd / shock/phantom.gdshader [28]
- gear/canopy.gd [29]
- addons/effekseer/src/EffekseerSound.gd / addons/effekseer/plugin.cfg [30]
- addons/effekseer/plugin.gd [31]
- addons/effekseer/src/EffekseerEditorMenu.gd [32]
- addons/effekseer/src/EffekseerEffectImportPlugin.gd [33]
- addons/effekseer/src/EffekseerResourceImportPlugin.gd [34]
- src/stage/loot_service.gd / data/chests.json [35]
- src/stage/journal.gd / data/journal.json [36]
- src/stage/loadout.gd / gear/progress.gd [37]
- src/stage/loadout.gd [38]
- src/stage/companion.gd / data/party.json [39]
- src/stage/loadout.gd / gear/progress.gd [40]
- hero/check_hunt.gd [41]
- hero/test_beasts.gd / TEST Linh Thu.cmd [42]
- hamlet/clouds.gdshader [43]
- hero/check_console.gd [44]
- hero/check_expansion.gd [45]
- hero/check_initiation.gd [46]
- hero/test_trial.gd / TEST Do Kiep.cmd [47]
- hero/test_judgment.gd / TEST Tram Hon.cmd [48]
- addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd [49]
- gear/realm_power.gd [50]
- hero/check_cultivation.gd [51]
- hero/check_market.gd [52]
- meadow.gdshader [53]
- land.gdshader [54]
- tree.gdshader [55]

## God Nodes (most connected - your core abstractions)
1. `game.gd::_input` - 32 edges
2. `game.gd::_process` - 28 edges
3. `hero/van_tri.gd::poly` - 28 edges
4. `hero/van_tri.gd::_draw` - 27 edges
5. `hero/van_tri.gd::line` - 25 edges
6. `âm.gd::play` - 24 edges
7. `game.gd::change_zone` - 23 edges
8. `game.gd::cast` - 23 edges
9. `hero/van_tri.gd::orb` - 23 edges
10. `game.gd::say` - 22 edges

## Surprising Connections (you probably didn't know these)
- `game.gd::save_state` --calls--> `hero/cultivation.gd::serialize`  [INFERRED]
  game.gd → hero/cultivation.gd
- `game.gd::save_state` --calls--> `hero/estate.gd::record`  [INFERRED]
  game.gd → hero/estate.gd
- `game.gd::save_state` --calls--> `hero/linh_thu.gd::save`  [INFERRED]
  game.gd → hero/linh_thu.gd
- `game.gd::save_state` --calls--> `hero/main_story.gd::record`  [INFERRED]
  game.gd → hero/main_story.gd
- `game.gd::load_state` --calls--> `hero/linh_thu.gd::restore`  [INFERRED]
  game.gd → hero/linh_thu.gd

## Import Cycles
- None detected.

## Communities (59 total, 8 thin omitted)

### Community 0 - "game.gd / hero/village_law.gd [0]"
Cohesion: 0.06
Nodes (111): game.gd::_input, game.gd::_notification, game.gd::_process, game.gd::_ready, game.gd::accept, game.gd::access_zone, game.gd::add_foe, game.gd::advance (+103 more)

### Community 1 - "actors.gd / hero/son_quy.gd [1]"
Cohesion: 0.05
Nodes (66): actors.gd::_draw, actors.gd::beast_pose_key, actors.gd::beast_rig, actors.gd::disc, actors.gd::draw_beast_aura, actors.gd::flap_wing, actors.gd::human, actors.gd::is_creep (+58 more)

### Community 2 - "hero/van_tri.gd [2]"
Cohesion: 0.17
Nodes (53): hero/van_tri.gd::_draw, hero/van_tri.gd::apply_spine, hero/van_tri.gd::axial_boot, hero/van_tri.gd::axial_coat, hero/van_tri.gd::axial_crown, hero/van_tri.gd::back_head, hero/van_tri.gd::belt_ribbons, hero/van_tri.gd::blade_tip (+45 more)

### Community 3 - "hud.gd / hero/cultivation_panel.gd [3]"
Cohesion: 0.12
Nodes (46): hero/cultivation_panel.gd::alchemy, hero/cultivation_panel.gd::draw, hero/cultivation_panel.gd::duration, hero/cultivation_panel.gd::landscape, hero/cultivation_panel.gd::realms, hero/cultivation_panel.gd::setup, hero/cultivation_panel.gd::spirit_root, hero/cultivation_panel.gd::training (+38 more)

### Community 4 - "hamlet/outlands.gd / hamlet/vault.gd [4]"
Cohesion: 0.10
Nodes (45): hamlet/outlands.gd::add_route, hamlet/outlands.gd::bridge_lift, hamlet/outlands.gd::cascade, hamlet/outlands.gd::channel_edge, hamlet/outlands.gd::create, hamlet/outlands.gd::estate_ground, hamlet/outlands.gd::foliage, hamlet/outlands.gd::gateway (+37 more)

### Community 5 - "gear/inventory.gd / gear/tiles.gd [5]"
Cohesion: 0.13
Nodes (42): gear/inventory.gd::_init, gear/inventory.gd::attributes, gear/inventory.gd::bag, gear/inventory.gd::btn, gear/inventory.gd::compare_tip, gear/inventory.gd::draw, gear/inventory.gd::elevate, gear/inventory.gd::elevate_button (+34 more)

### Community 6 - "src/stage/journey.gd / data/aurora.json [6]"
Cohesion: 0.09
Nodes (39): gear/progress.gd::calculate_stats, src/stage/journey.gd::allowance, src/stage/journey.gd::announce, src/stage/journey.gd::apply, src/stage/journey.gd::attack_scale, src/stage/journey.gd::base_goal, src/stage/journey.gd::boss_coins, src/stage/journey.gd::build (+31 more)

### Community 7 - "hero/linh_thu.gd / shock/shatter.gd [7]"
Cohesion: 0.10
Nodes (41): hero/linh_thu.gd::act, hero/linh_thu.gd::ai, hero/linh_thu.gd::available, hero/linh_thu.gd::burst, hero/linh_thu.gd::can_cast, hero/linh_thu.gd::choose_foe, hero/linh_thu.gd::confirm, hero/linh_thu.gd::distance (+33 more)

### Community 8 - "shock/tempest.gd / shock/inscription.gd [8]"
Cohesion: 0.12
Nodes (34): shock/edict.gdshader::fragment, shock/edict.gdshader::vertex, shock/inscription.gd::_draw, shock/inscription.gd::glyph, shock/inscription.gd::ink, shock/inscription.gd::stroke, shock/judgment.gdshader::fragment, shock/monsoon.gdshader::fragment (+26 more)

### Community 9 - "hero/estate.gd / game.gd [9]"
Cohesion: 0.12
Nodes (39): game.gd::field_target, game.gd::goal, game.gd::guide, game.gd::practice_goal, hero/estate.gd::advance_day, hero/estate.gd::build, hero/estate.gd::calendar, hero/estate.gd::command (+31 more)

### Community 10 - "hamlet/vankhe.gd / hero/companion.gd [10]"
Cohesion: 0.10
Nodes (36): hamlet/forage.gd::build, hamlet/forage.gd::lotus, hamlet/forage.gd::quartz, hamlet/fracture.gd::shatter, hamlet/fracture.gd::tick, hamlet/vankhe.gd::_exit_tree, hamlet/vankhe.gd::actor_point, hamlet/vankhe.gd::backdrop (+28 more)

### Community 11 - "shock/spirit_fx.gd / shock/pet_particles.gd [11]"
Cohesion: 0.12
Nodes (33): shock/dragon_drill.gdshader::fragment, shock/dragon_drill.gdshader::vertex, shock/pet_particles.gd::_process, shock/pet_particles.gd::_ready, shock/pet_particles.gd::burst, shock/pet_particles.gd::clear, shock/pet_particles.gd::refresh, shock/sky_axis.gdshader::fragment (+25 more)

### Community 12 - "addons/effekseer/src/EffekseerEffectInspector.gd / addons/effekseer/src/EffekseerEffectInspectorPlugin.gd [12]"
Cohesion: 0.10
Nodes (33): addons/effekseer/res/EffekseerEffectInspector2D.gdshader::fragment, addons/effekseer/res/EffekseerEffectInspector2D.gdshader::vertex, addons/effekseer/res/EffekseerEffectInspector3D.gdshader::fragment, addons/effekseer/res/EffekseerEffectInspector3D.gdshader::vertex, addons/effekseer/src/EffekseerEffectInspector.gd::_input_2d, addons/effekseer/src/EffekseerEffectInspector.gd::_input_3d, addons/effekseer/src/EffekseerEffectInspector.gd::_is_effect_playing, addons/effekseer/src/EffekseerEffectInspector.gd::_make_grid_mesh_2d (+25 more)

### Community 13 - "src/stage/loadout.gd / data/canopy.json [13]"
Cohesion: 0.10
Nodes (30): src/stage/journal.gd::multiplier, src/stage/loadout.gd::_init, src/stage/loadout.gd::affixes, src/stage/loadout.gd::apply_progression, src/stage/loadout.gd::awaken, src/stage/loadout.gd::base, src/stage/loadout.gd::bonus, src/stage/loadout.gd::bonus_drop (+22 more)

### Community 14 - "world.gd / shock/quy_fx.gd [14]"
Cohesion: 0.11
Nodes (31): game.gd::confirm_ground_target, shock/electric.gd::_draw, shock/electric.gd::_ready, shock/electric.gd::sheet, shock/quy_fx.gd::_draw, shock/quy_fx.gd::arc_at, shock/quy_fx.gd::beam, shock/quy_fx.gd::light (+23 more)

### Community 15 - "hero/quy_battle.gd / shock/sunder.gd [15]"
Cohesion: 0.12
Nodes (32): hero/quy_battle.gd::_init, hero/quy_battle.gd::add_spike, hero/quy_battle.gd::advance, hero/quy_battle.gd::arm, hero/quy_battle.gd::displace, hero/quy_battle.gd::face_target, hero/quy_battle.gd::finish, hero/quy_battle.gd::hit_circle (+24 more)

### Community 16 - "hamlet/garden.gd / hamlet/architecture.gd [16]"
Cohesion: 0.11
Nodes (31): hamlet/architecture.gd::boat, hamlet/architecture.gd::bunting, hamlet/architecture.gd::eave, hamlet/architecture.gd::fence, hamlet/architecture.gd::garlands, hamlet/architecture.gd::hall, hamlet/architecture.gd::inscribe, hamlet/architecture.gd::lantern (+23 more)

### Community 17 - "hero/cultivation.gd / data/cultivation.json [17]"
Cohesion: 0.13
Nodes (30): hero/cultivation.gd::act, hero/cultivation.gd::active_root, hero/cultivation.gd::apply_stats, hero/cultivation.gd::ascend, hero/cultivation.gd::can_roll, hero/cultivation.gd::cost, hero/cultivation.gd::credit_time, hero/cultivation.gd::defeat (+22 more)

### Community 18 - "gear/draw_relics.cjs [18]"
Cohesion: 0.21
Nodes (30): gear/draw_relics.cjs::arc, gear/draw_relics.cjs::be, gear/draw_relics.cjs::both, gear/draw_relics.cjs::chunk, gear/draw_relics.cjs::cord, gear/draw_relics.cjs::disc, gear/draw_relics.cjs::flame, gear/draw_relics.cjs::gear (+22 more)

### Community 19 - "hamlet/builder.gd / hamlet/surface.gdshader [19]"
Cohesion: 0.11
Nodes (28): hamlet/builder.gd::anchor, hamlet/builder.gd::bar, hamlet/builder.gd::batches, hamlet/builder.gd::begin_site, hamlet/builder.gd::block, hamlet/builder.gd::box, hamlet/builder.gd::end_site, hamlet/builder.gd::finish_faces (+20 more)

### Community 20 - "hero/console.gd [20]"
Cohesion: 0.19
Nodes (26): hero/console.gd::apply_fields, hero/console.gd::apply_power, hero/console.gd::apply_stats, hero/console.gd::begin, hero/console.gd::button, hero/console.gd::clear_stats, hero/console.gd::close, hero/console.gd::edit (+18 more)

### Community 21 - "shock/formation.gd / hamlet/crater.gd [21]"
Cohesion: 0.14
Nodes (22): hamlet/crater.gd::build, hamlet/crater.gd::build_rocks, hamlet/crater.gd::build_smoke, hamlet/crater.gd::clear, hamlet/crater.gd::ground_drop, hamlet/crater.gd::set_cutout, hamlet/crater.gd::tick, hamlet/crater.gd::tri (+14 more)

### Community 22 - "gear/treasury.gd / data/treasury.json [22]"
Cohesion: 0.18
Nodes (22): gear/progress.gd::reward, gear/treasury.gd::_init, gear/treasury.gd::boost, gear/treasury.gd::change, gear/treasury.gd::clear_dungeon, gear/treasury.gd::count, gear/treasury.gd::grade, gear/treasury.gd::grant (+14 more)

### Community 23 - "zones.gd / hamlet/layout.gd [23]"
Cohesion: 0.18
Nodes (21): hamlet/layout.gd::bank, hamlet/layout.gd::bed, hamlet/layout.gd::blocked, hamlet/layout.gd::bridge, hamlet/layout.gd::height_at, hamlet/layout.gd::point, hamlet/layout.gd::rise, hamlet/layout.gd::stream (+13 more)

### Community 24 - "hero/main_story.gd [24]"
Cohesion: 0.24
Nodes (21): hero/main_story.gd::_init, hero/main_story.gd::amount, hero/main_story.gd::command, hero/main_story.gd::defeated, hero/main_story.gd::draw, hero/main_story.gd::duel_site, hero/main_story.gd::event, hero/main_story.gd::goal (+13 more)

### Community 25 - "gear/progress.gd / src/stage/loadout.gd [25]"
Cohesion: 0.19
Nodes (19): gear/progress.gd::_init, gear/progress.gd::art_name, gear/progress.gd::can_study, gear/progress.gd::cast, gear/progress.gd::cost, gear/progress.gd::fee, gear/progress.gd::impact, gear/progress.gd::open_arts (+11 more)

### Community 26 - "hero/check_story.gd / hero/test_xich_uyen.gd [26]"
Cohesion: 0.14
Nodes (12): hero/check_story.gd::_initialize, hero/check_story.gd::check, hero/check_story.gd::run, hero/test_cultivation.gd::_initialize, hero/test_cultivation.gd::run, hero/test_market.gd::_initialize, hero/test_market.gd::preview, hero/test_xich_uyen.gd::_initialize (+4 more)

### Community 27 - "src/stage/loadout.gd / gear/progress.gd [27]"
Cohesion: 0.16
Nodes (19): gear/progress.gd::compare, gear/progress.gd::drink, src/stage/loadout.gd::access, src/stage/loadout.gd::compatible, src/stage/loadout.gd::level_of, src/stage/loadout.gd::offer, src/stage/loadout.gd::period, src/stage/loadout.gd::potion (+11 more)

### Community 28 - "shock/sunder_fx.gd / shock/phantom.gdshader [28]"
Cohesion: 0.26
Nodes (15): shock/eclipse.gdshader::fragment, shock/phantom.gdshader::fragment, shock/phantom.gdshader::line_light, shock/sunder_fx.gd::_draw, shock/sunder_fx.gd::_ready, shock/sunder_fx.gd::blade_frame, shock/sunder_fx.gd::eruption, shock/sunder_fx.gd::gather (+7 more)

### Community 29 - "gear/canopy.gd [29]"
Cohesion: 0.33
Nodes (14): gear/canopy.gd::background, gear/canopy.gd::card, gear/canopy.gd::details, gear/canopy.gd::draw, gear/canopy.gd::glyph, gear/canopy.gd::icon, gear/canopy.gd::level, gear/canopy.gd::name_of (+6 more)

### Community 30 - "addons/effekseer/src/EffekseerSound.gd / addons/effekseer/plugin.cfg [30]"
Cohesion: 0.15
Nodes (10): addons/effekseer/src/EffekseerSound.gd::_player_finished, addons/effekseer/src/EffekseerSound.gd::check_playing, addons/effekseer/src/EffekseerSound.gd::check_playing_tag, addons/effekseer/src/EffekseerSound.gd::load_sound, addons/effekseer/src/EffekseerSound.gd::pause, addons/effekseer/src/EffekseerSound.gd::pause_tag, addons/effekseer/src/EffekseerSound.gd::play, addons/effekseer/src/EffekseerSound.gd::stop (+2 more)

### Community 31 - "addons/effekseer/plugin.gd [31]"
Cohesion: 0.22
Nodes (12): addons/effekseer/plugin.gd::_clear, addons/effekseer/plugin.gd::_disable_plugin, addons/effekseer/plugin.gd::_edit, addons/effekseer/plugin.gd::_enter_tree, addons/effekseer/plugin.gd::_exit_tree, addons/effekseer/plugin.gd::_handles, addons/effekseer/plugin.gd::_make_visible, addons/effekseer/plugin.gd::add_editor_setting (+4 more)

### Community 32 - "addons/effekseer/src/EffekseerEditorMenu.gd [32]"
Cohesion: 0.22
Nodes (12): addons/effekseer/src/EffekseerEditorMenu.gd::_enter_tree, addons/effekseer/src/EffekseerEditorMenu.gd::_exit_tree, addons/effekseer/src/EffekseerEditorMenu.gd::_find_viewports, addons/effekseer/src/EffekseerEditorMenu.gd::_on_editor_play_button_pressed, addons/effekseer/src/EffekseerEditorMenu.gd::_process, addons/effekseer/src/EffekseerEditorMenu.gd::_set_editor_play_button_state, addons/effekseer/src/EffekseerEditorMenu.gd::_update_editor_play_button_state, addons/effekseer/src/EffekseerEditorMenu.gd::clear (+4 more)

### Community 33 - "addons/effekseer/src/EffekseerEffectImportPlugin.gd [33]"
Cohesion: 0.17
Nodes (12): addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_import_options, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_import_order, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_importer_name, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_option_visibility, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_preset_count, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_preset_name, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_priority, addons/effekseer/src/EffekseerEffectImportPlugin.gd::_get_recognized_extensions (+4 more)

### Community 34 - "addons/effekseer/src/EffekseerResourceImportPlugin.gd [34]"
Cohesion: 0.17
Nodes (12): addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_import_options, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_import_order, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_importer_name, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_option_visibility, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_preset_count, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_preset_name, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_priority, addons/effekseer/src/EffekseerResourceImportPlugin.gd::_get_recognized_extensions (+4 more)

### Community 35 - "src/stage/loot_service.gd / data/chests.json [35]"
Cohesion: 0.32
Nodes (10): src/stage/loadout.gd::open_many, src/stage/loot_service.gd::_init, src/stage/loot_service.gd::boss_rewards, src/stage/loot_service.gd::chest, src/stage/loot_service.gd::enhance, src/stage/loot_service.gd::flask, src/stage/loot_service.gd::materials, src/stage/loot_service.gd::odds (+2 more)

### Community 36 - "src/stage/journal.gd / data/journal.json [36]"
Cohesion: 0.27
Nodes (10): src/stage/journal.gd::chance, src/stage/journal.gd::claim, src/stage/journal.gd::claimed, src/stage/journal.gd::eligible, src/stage/journal.gd::enhance, src/stage/journal.gd::growth, src/stage/journal.gd::lines, src/stage/journal.gd::progress (+2 more)

### Community 37 - "src/stage/loadout.gd / gear/progress.gd [37]"
Cohesion: 0.21
Nodes (12): gear/progress.gd::collect, src/stage/loadout.gd::add, src/stage/loadout.gd::change_class, src/stage/loadout.gd::clear_forge, src/stage/loadout.gd::fits, src/stage/loadout.gd::pickup, src/stage/loadout.gd::profession, src/stage/loadout.gd::promoted (+4 more)

### Community 38 - "src/stage/loadout.gd [38]"
Cohesion: 0.23
Nodes (12): src/stage/loadout.gd::available, src/stage/loadout.gd::equip_skill, src/stage/loadout.gd::equipped_branch, src/stage/loadout.gd::learn, src/stage/loadout.gd::move_price, src/stage/loadout.gd::move_rank, src/stage/loadout.gd::normalize_bar, src/stage/loadout.gd::reached (+4 more)

### Community 39 - "src/stage/companion.gd / data/party.json [39]"
Cohesion: 0.25
Nodes (8): src/stage/companion.gd::awake, src/stage/companion.gd::claim, src/stage/companion.gd::eligible, src/stage/companion.gd::factor, src/stage/companion.gd::passives, src/stage/companion.gd::power, src/stage/companion.gd::status, src/stage/companion.gd::unlocked

### Community 40 - "src/stage/loadout.gd / gear/progress.gd [40]"
Cohesion: 0.27
Nodes (11): gear/progress.gd::serialize, src/stage/loadout.gd::can_fuse, src/stage/loadout.gd::count, src/stage/loadout.gd::forge, src/stage/loadout.gd::forge_code, src/stage/loadout.gd::forge_fee, src/stage/loadout.gd::pack, src/stage/loadout.gd::required (+3 more)

### Community 41 - "hero/check_hunt.gd [41]"
Cohesion: 0.53
Nodes (8): hero/check_hunt.gd::_initialize, hero/check_hunt.gd::check, hero/check_hunt.gd::check_area, hero/check_hunt.gd::check_boss, hero/check_hunt.gd::check_garden, hero/check_hunt.gd::check_power, hero/check_hunt.gd::check_wave, hero/check_hunt.gd::run

### Community 42 - "hero/test_beasts.gd / TEST Linh Thu.cmd [42]"
Cohesion: 0.39
Nodes (6): hero/test_beasts.gd::_initialize, hero/test_beasts.gd::cards, hero/test_beasts.gd::controls, hero/test_beasts.gd::run, hero/test_beasts.gd::show_cards, hero/test_beasts.gd::visit

### Community 43 - "hamlet/clouds.gdshader [43]"
Cohesion: 0.60
Nodes (4): hamlet/clouds.gdshader::cloud, hamlet/clouds.gdshader::fragment, hamlet/clouds.gdshader::hash, hamlet/clouds.gdshader::vertex

### Community 44 - "hero/check_console.gd [44]"
Cohesion: 0.60
Nodes (4): hero/check_console.gd::_initialize, hero/check_console.gd::check, hero/check_console.gd::key, hero/check_console.gd::run

### Community 45 - "hero/check_expansion.gd [45]"
Cohesion: 0.70
Nodes (4): hero/check_expansion.gd::_initialize, hero/check_expansion.gd::check, hero/check_expansion.gd::check_wilds, hero/check_expansion.gd::run

### Community 46 - "hero/check_initiation.gd [46]"
Cohesion: 0.70
Nodes (4): hero/check_initiation.gd::_initialize, hero/check_initiation.gd::check, hero/check_initiation.gd::check_estate, hero/check_initiation.gd::run

### Community 49 - "addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd [49]"
Cohesion: 0.50
Nodes (3): addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd::_get_gizmo_name, addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd::_has_gizmo, addons/effekseer/src/EffekseerEmitter3DGizmoPlugin.gd::_redraw

### Community 50 - "gear/realm_power.gd [50]"
Cohesion: 1.00
Nodes (3): gear/realm_power.gd::apply, gear/realm_power.gd::floor_power, gear/realm_power.gd::total

### Community 51 - "hero/check_cultivation.gd [51]"
Cohesion: 0.67
Nodes (3): hero/check_cultivation.gd::_initialize, hero/check_cultivation.gd::check, hero/check_cultivation.gd::run

### Community 52 - "hero/check_market.gd [52]"
Cohesion: 0.67
Nodes (3): hero/check_market.gd::_initialize, hero/check_market.gd::check, hero/check_market.gd::run

## Knowledge Gaps
- **155 isolated node(s):** `actors.gd::beast_pose_key`, `addons/effekseer/plugin.gd::_exit_tree`, `addons/effekseer/plugin.gd::_handles`, `addons/effekseer/plugin.gd::_edit`, `addons/effekseer/plugin.gd::_clear` (+150 more)
  These have ≤1 connection - possible missing edges. (Counts symbols only; 179 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **8 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `world.gd::setup` connect `world.gd / shock/quy_fx.gd [14]` to `hamlet/outlands.gd / hamlet/vault.gd [4]`, `hamlet/vankhe.gd / hero/companion.gd [10]`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Are the 12 inferred relationships involving `game.gd::_input` (e.g. with `gear/progress.gd::cast` and `hero/console.gd::handle`) actually correct?**
  _`game.gd::_input` has 12 INFERRED edges - model-reasoned connections that need verification._
- **What connects `actors.gd::beast_pose_key`, `addons/effekseer/plugin.gd::_exit_tree`, `addons/effekseer/plugin.gd::_handles` to the rest of the system?**
  _155 weakly-connected nodes found - possible missing edges._
- **Should `game.gd / hero/village_law.gd [0]` be split into smaller, more focused modules?**
  _Cohesion score 0.05892053973013493 - nodes in this community are weakly interconnected._
- **Why does `game.gd::spawn_boss` connect `game.gd / hero/village_law.gd [0]` to `hero/quy_battle.gd / shock/sunder.gd [15]`?**
  _High betweenness centrality (0.002) - this node is a cross-community bridge._
- **Are the 16 inferred relationships involving `game.gd::_process` (e.g. with `gear/field_loot.gd::tick` and `gear/progress.gd::tick`) actually correct?**
  _`game.gd::_process` has 16 INFERRED edges - model-reasoned connections that need verification._
- **Should `actors.gd / hero/son_quy.gd [1]` be split into smaller, more focused modules?**
  _Cohesion score 0.05092276144907724 - nodes in this community are weakly interconnected._