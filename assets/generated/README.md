# High-resolution reference artwork

Generated with the built-in image generation tool, then copied into this project. The source crops were inspected first. These are faithful style/composition redraws, not exact restorations of missing pixels. All labels/buttons are rendered in Flutter for sharp text.

| File | Production prompt brief |
| --- | --- |
| royal_navigation.png | One five-cell horizontal transparent sprite atlas. Emerald medallions with polished gold wreaths: palace, crowned controller, star, envelope, crowned profile. Match the supplied icon style; equal cells, crisp sculpted detail, no text. |
| game_icons.png | One five-cell transparent sprite atlas in the supplied glossy 3D game style: gold treasure chest, football/trophy, cherry/bell reels, vegetable wheel, golden tiger versus ice dragon. Equal cells, gold rounded frames, no text. |
| family_event.png | Faithful wide violet/magenta and carved-gold award banner: left crowned oval medallion, three crowned ranking frames on the right, gold stars and trophies. Empty text areas, sharp filigree, no text. |
| cp_event.png | Faithful wide pink/violet/gold couple ranking banner: formal romantic couple and roses on the left, three crowned golden ranking frames to the right. Preserve composition and wedding atmosphere; no text. |
| coin_event.png | Faithful wide gold/burgundy bonus banner: seated king left, coins and royal palace, overflowing treasure chest right. Preserve blank central title area and crisp cinematic gold detail; no text. |
| palace_header.png | Pale ivory/gold symmetrical palace header, gilded side columns, arch and four lanterns, emerald accents, empty central area, fade to #FFFAFF. Match the supplied header atmosphere, sharp carving, no text. |
| headphone_room.png | Recreate only the supplied room background: black over-ear headphones with emerald rim light, neon waveform and glossy floor reflection. Remove every screenshot UI element. Portrait, sharp 3D illustration, no text. |

| lucky_gifts.png | Transparent 4×2 equal-cell sprite atlas matching the supplied lucky gift silhouettes: ruby crown, winged heart, emerald sceptre, sapphire tiara, red throne, blue orb, sun brooch, royal red cape. Polished gold/jewel 3D detail, no text. |

The atlas images are composed as sprites at render time in `RoyalAtlasIcon`; their original alpha is preserved. User-supplied avatar frames remain separately available in `assets/supplied/frames/`.

## Sharpness revision (2026-12-27)

The active revision uses source-derived high-resolution artwork, with all interactive text, prices, menu glyphs, tabs, borders and buttons drawn by Flutter. Earlier generated files remain for provenance; active selection is in `SuppliedArt`.

| Active files | Source-based prompt brief |
| --- | --- |
| navigation_reference_hd.png | Restore the supplied five-cell icon atlas: palace, crowned castle, floral medallion, envelope, woman portrait. Preserve silhouettes, colors and equal cell centers, crisp gold/emerald detail. No UI labels. |
| palace_reference_hd.png | Clean and restore the supplied palace header crop. Preserve exact angular arches, hanging lanterns, columns and ivory/gold palette. Remove screenshot text and controls. |
| profile_badges_hd.png | Restore five supplied badge illustrations: crown, purple gift, invitation, mall and agency. Equal cells, sharp metallic detail, no labels. |
| games_reference_hd.png | Restore the supplied five game icons in equal cells. Preserve their original objects, composition and colors; sharp illustrated detail, no extra UI. |
| food_reference_hd.png | Restore a 3×3 atlas of the eight supplied food-wheel illustrations and central salad. Equal cell spacing, crisp illustrated objects, no multiplier text or UI circles. |
| relation_cp_hd.png, relation_friend_hd.png, relation_sister_hd.png, relation_brother_hd.png | Restore each supplied relation background, preserving character positions, winged heart/star, framing, palette and ornament. Remove screenshot avatars, tabs, buttons, labels and controls. High-resolution illustration, no added UI. |
| featured_0_hd.png through featured_2_hd.png | Restore each supplied featured-room poster and its decorative title artwork. Preserve original portraits/composition. Remove live badge, counts and room metadata; crisp artwork. |
| family_event_hd.png, cp_event_hd.png, coin_event_hd.png, recharge_event_hd.png, support_event_hd.png, stars_event_hd.png | Restore each corresponding supplied event banner. Preserve ornament, figures, objects, palette and arrangement; clean screenshot compression. Remove interactive labels/controls. |
| svip_benefits_1_hd.png, svip_benefits_6_hd.png, svip_benefits_8_hd.png | Restore each supplied 3×3 privilege-art atlas. Preserve per-cell subject and palette; remove card borders, labels and play buttons. Render only crisp illustration. |
| svip_stage_1_hd.png through svip_stage_8_hd.png | Restore the corresponding supplied stage crop in its original 368:310 composition. Preserve cathedral/palace, plinth, gold rails, glow and mascot: red wolf, silver stag, snow leopard, elephant, white tiger, green dragon, lion, unicorn. Preserve each source palette. Remove UI; high-resolution illustrated detail. |
| headphone_room_reference.png | Clean the supplied headphone-room background in the same composition and scale: black/emerald headphones, waveform and reflective floor. Remove every screenshot control, avatar and label. |
| wallet_reference.png | Clean the supplied ivory/green palace-and-treasure wallet background. Preserve composition; remove every tab, label, amount, button and screenshot control. |

These briefs describe the generation prompts and source constraints. Generated art is a faithful redraw, not recovered original vector art. Original tool outputs were kept in the Codex generated-images directory; project copies are bundled here.
