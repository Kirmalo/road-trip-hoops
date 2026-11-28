# Phase 12 summary: Legends, Chapter 4 (the New Generation)

Version stays 1.0.0. The web link and the release files in `build/release/` (not in git) are rebuilt from this commit
by the publish step (P12-32): the web ZIP and the debug APK (the signed APK needs the owner's key,
`docs/release/ANDROID.md`).

## What is new
- Chapter 4 of LEGENDS, open at 72 stars or 48 legend tokens (whichever comes first; no Chapter 3 finale needed). It
  is the last chapter. Six new original legends, each with a challenge game, story scenes and portraits. Three wear
  visible cyber parts (look only: the play edge is the signature move, the same size as any legend's), three are all
  natural. Tokens 1/2/3 by level (21 more). A finale to 21 (Overclock, Updraft and Halfcourt).
  - Overclock (Tavian Brightwell, #17, cyber: glowing leg braces): a race to 11 before his crew gets 10. Signature top
    gear: his turbo is 10% faster.
  - Long Shadow (Calder Ostrander, #56, natural): a comeback from 0-1 (to 15). Signature rim run: a little faster for
    3 s after his team gets the ball, and he runs to the rim.
  - Glitch (Cosimo Draycott, #25, cyber: chrome forearm): 2 stops, blocks or steals on him (to 15). Signature
    hesitation: a crossover that does not beat his man freezes him for a moment. Drawn with the new combo dribble
    (between the legs, behind the back).
  - Updraft (Silvan Ingleby, #57, natural): hold him under 6 (to 11). Signature putback: a miss he takes near the rim
    goes straight back up, a tip or a dunk.
  - Halfcourt (Emrys Tregarth, #39, natural): he starts on fire and cools after 3 misses in a row (to 15). Signature
    hot hand: on fire after 2 makes in a row (everyone else 3).
  - Firewall (Kasimir Oyelaran, #51, cyber: lime visor): score 4 yourself on him and win (to 11), the hardest one on
    purpose. Signature swat: blocks on jump shots, 1.5 times the chance and 1 ft more reach.
- The NEON DOME court (dark glass floor, lime lines, violet key, violet light rings, chrome rail), the "Escalate" track
  (congusbongus, CC-BY 3.0) and the FAST BREAK rules: everyone 8% faster, stamina back 15% faster, dead-ball pauses
  40% shorter, and a shot within 5 s of getting the ball goes in 20% more often. The effect is meant to stay subtle.
- Six new mentor perks (Road Trip games only): Overclock's fresh legs, Long Shadow's head start, Glitch's pump fake,
  Updraft's second chance, Halfcourt's early shot, Firewall's closeout.
- The 4th era team in Quick Game: THE NEW GENERATION (Overclock, Updraft and Halfcourt, stats evened to 50, signature
  moves on, no perks). It opens once those three are unlocked. NEON DOME then joins the COURT list after BIG STAGE,
  with FAST BREAK and its music.
- Legends now has an end. 24 legends in 4 chapters, 84 tokens. Winning the last finale plays its scene, then a closing
  scene once: the old laced ball goes from Steeple to Rooftop to Deep End, then to Glitch and Halfcourt together. The
  timeline then shows a gold "LEGENDS COMPLETE" banner, and the Hall a full banner. Tap it to see the ending again.
- The Hall, the Road Trip draft and the timeline show four eras. Still only one legend may start, whatever his era,
  next to one boss.
- Owner calls during the phase: a futuristic chapter (three cyber, three natural), the six names and numbers (Emrys
  for Halfcourt), the finale three, no CYBER / NATURAL tag, a steady glow, the look sample, the combo dribble, NEON
  DOME, Escalate, a darker lime for the tags (#466e14), FAST BREAK at speed 1.08 and early shots 1.20, the
  challenge changes (Long Shadow 0-1, Halfcourt 3 misses, Firewall 4 points), the four perk sizes, and the era team
  balance and Firewall's swat kept as measured.

## How to try it on the tablet
Play at https://kirmalo.github.io/road-trip-hoops/, or download the repo ZIP and re-import it in the Godot editor.
Saves and Legends progress carry over. Chapter 4 opens at 72 stars (every trip game won on Hard) or 48 tokens. Tokens
are the real way in: Chapters 1-3 on Hard give 63, all three on Normal give 42 (6 short), Chapters 1-2 on Normal plus
Chapter 3 on Hard give 49. Then LEGENDS, the fourth panel, pick a level on the chapter view and PLAY.

## QA
`docs/qa/phase12-*.md` and `docs/qa/phase12.md` (final: release-ready, no new bugs). Bug P12-B1 (two perk texts cut
off in the Hall) is fixed. Every test mode passes; all four chapters play through on every level, and Hard reaches
LEGENDS COMPLETE (84/84). 200 autoplay games match Phase 11 (61 shots, 53% made, about 9:38, offensive rebounds 26%,
interceptions 2.9). BLUE 48.5% (no side lean). The web build loads by touch and starts a Chapter 4 challenge with no
errors. Chapter 4 measured Normal about 45%, Hard about 33%, the finale 45% / 30%, Firewall about 14%. The Hard ramp
with a New Generation legend drafted is 41% (Phase 11 44%). The New Generation in Quick Game is about 57% against the
crews; a Phase 11 build opens Phase 12 saves without a crash.

## Known issues and notes
- Overclock's leg braces are hard to see in his own lime kit; clearer in your colors.
- The flat view (test mode) draws no player sheets, so no cyber parts show there.
- The pump fake and second chance perks stay weak (under 2 stat points; they seldom come up), as the owner kept them.
- Firewall's swat is a sure block on Hard (it hits the cap), as the owner kept it.
- Updraft's putback is rare: under one a game, even in his own challenge. Hesitation, swat and rim run never play in Quick Game (not in
  the finale three), only in Chapter 4 or with a drafted Glitch, Firewall or Long Shadow.
- Small things: the ON FIRE popup can land on the score message for a moment; on a very wide screen a wood strip sits
  beside the NEON DOME panel and the gold rail stops at Chapter 1.

## Open for the owner
- Listen to the Escalate loop, and the Techno drive loop point from Phase 11.
- Q1. Chapter 4 on the tablet: how do the six challenges and the finale feel?
  - a) About right: a step harder than Chapter 3
  - b) Too hard (say which ones)
  - c) Too easy (say which ones)
- Q2. Overclock's leg braces in his own kit:
  - a) Keep them as they are
  - b) A brighter chrome strut
  - c) The light line in white or violet instead of lime
- Q3. Legends is complete. What comes next?
  - a) One-on-one challenges (the plan says "added later")
  - b) Legends cosmetics and the token ladder (an era jersey and an era ball in the LOCKER)
  - c) An ALL-TIME game: your crew against three legends from three eras, to 21
  - d) Single legends in Quick Game
  - e) Something else (tell us)
- Q4. The test `--legends-test-four` now only swaps the real Chapter 4 for stand-ins (like `--legends-test-three`):
  - a) Keep it, marked "stand-in only"
  - b) Retire it (and `-three` / `-two`); the real chapters cover the walk
