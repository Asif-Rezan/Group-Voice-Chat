# UI sharpness and reference audit

Reference: the user-supplied WhatsApp image/video folder, inspected as visual material. This document records the current implementation, not a certification of pixel identity.

| Component | Current rendering | Reference coverage / remaining difference |
| --- | --- | --- |
| Home header and bottom tabs | Native Flutter text, selection marks and hit targets; high-resolution icon sprites | Five destinations, source gold/emerald palette; live account/room content differs from the recording |
| Palace header | High-resolution redraw of the supplied palace crop | Same architectural composition; generated details cannot restore original pixels |
| Event banners and featured rooms | High-resolution source-derived artwork; native labels/counts | Source decorative video appears only at the edges to avoid a low-resolution overlay over sharp artwork |
| Profile | Native statistics, labels, membership cards, menu glyphs and borders | Source spacing and ordering; current account avatar and statistics are retained |
| Frame store | Native purple cards, price labels, purchase/equip controls | All 45 supplied frame images retained; the source JPEGs themselves have limited resolution |
| Wallet | Native tabs, amounts, package cards, form controls | Sharp background redraw; credits are explicitly local preview credits, production payments are deferred |
| Relations | Native tabs, avatars, bind controls, level text; four high-resolution backgrounds | Source compositions for CP/Friend/Sister/Brother; non-CP binding is a personal preview |
| SVIP | Native tier strip, privilege labels, cards; eight high-resolution stage posters | Eight correctly sampled silent stage clips; detailed benefit artwork is available from tiers 1, 6 and 8, with fallback for the other tiers |
| Nine-seat room | Native header, heart shapes, seat numbering and footer; clean headphone background | HOST + eight seats; current room content differs from source |
| Fifteen-seat room | Native sharp microphone badges, counters, controls | Source four-column arrangement and gray/blue background |
| Gifts | Native categories, names, amounts and buttons; high-resolution Lucky atlas | 40 local entries; some other thumbnails remain limited by source resolution; two recorded effects, generic effects for remaining gifts |
| Game lobby | Native titles/buttons and high-resolution game icons | Twelve lobby entries; remote games replaced with local practice implementations |
| Food wheel | Native circle layout, labels, stakes, result and rank controls; high-resolution food sprites | Local practice outcome logic, not original remote game algorithms |
| Signup | Native fields, country/date selectors, gender controls and submit | Source ivory layout; existing Firebase authentication preserved |

## Animation limits

All copied recording clips are silent. Avatar-frame motion is procedural shimmer/pulse over supplied JPEGs, not recovered SVGA source. Decorative stage/banner clips retain source timing, but the high-resolution center artwork is static. Exact full-resolution animation cannot be reconstructed from these compressed recordings alone.

Native review screenshots and integration checks are produced by `integration_test/reference_ui_test.dart`, using an isolated in-memory account. Production account data is not overwritten.
