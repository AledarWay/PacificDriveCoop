# CoopSync (Pacific Drive co-op) — handoff for a new chat (2026-12-29)

Read this first, then `NOTES.md` (same folder: the full engineering log, newest sections at the end).
The owner writes in Russian; answers, task lists and summaries in Russian. Code, comments, NOTES in English.

## 2027-01-02 - Tourist probes and final regression, alpha23 pending

Quick 49/50. One runover driver missed the visual throw while the walker took the hit. Three unchanged default reruns of range/runover/revisit passed 117/117. At 15 FPS range and runover passed but revisit guest cost remains variable. No real two-PC run yet.

## 2027-01-02 - Surplus building variants, alpha23 pending

Drive 26/26 and no extra actors after cleanup. Old senders still support swaps but do not authorize cleanup of surplus frames. Check other zone seeds on two PCs.

## 2027-01-02 - Car sampling, radio controls and frame work, alpha23 pending

Position limits remain 30 cm, with <=100 ms sample skew. Radio 16/16 and owncar-guest 15/15 in Quick. Watch the lower polling rate for exterior parts, trunk checks and lights under load while both players drive their own cars. The guest can still exceed the 8 ms target at 15 FPS.

## 2027-01-02 - Tourist sway echo, alpha23 pending

Delayed 15 FPS range 12/12. Quick 46/50. Unchanged retries range 12/12, owncar-guest 11/11, twin-radio 16/16 and revisit 14/14. Watch for missing test mines, vehicle lag, radio timing and frame cost.

## 2027-01-01 - Late weather assets, alpha23 pending

Packet regression failed on the old cache and passes now. Quick 49/50, range reported an extra TS. Nextzone 50 paired samples peaked at 0.4% sun and fog difference.

## 2027-01-01 - Rear exit impulse, alpha23 pending

Quick 50/50 and delayed 15 FPS backseat 25/25. All three driver peaks 0.0 degrees in both runs. Verify in-car E on two PCs.

## 2027-01-01 - Rear exit door identity, alpha23 pending

Quick 50/50. Backseat 23/23 also at 15 FPS with -Lag 120,40,1. Driver twitch remains measurable up to 9.8 degrees in these runs. No forced physics changes. Still need a live travel during the exit window.

## 2027-01-01 - low FPS collision damage, alpha23 pending

Quick 50/50. Alternating default and 15 FPS rear impacts 88/88. Four more at 15 FPS 120,40,1 passed 44/44. Both owners and replicas checked. Oblique collisions and real two-PC play still need coverage.

## 2027-01-01 - live loot container capacity

Quick 50/50. With HotrodPurple returned after a battery, the host container rejected the decal. The old test timed a transfer that never started. Verify each rejection leaves one carried item and no container copy, make room and time the accepted put with the original 2000 ms limit. Default and 15 FPS 120,40,1 both passed 17/17. Default delivery took 695 ms. Test-only change.

## 2026-12-31 - contact crash during scratch reload, alpha23 pending

PID 86528 crashed on SlateLoadingThread5 during the second Forest 15 load. No evidence that this was a duplicate request. Graphics batches passed 8/8 direct and 8/8 legacy. This does not establish an engine fix. Quick 49/50 with a full container in loot-live.

## 2026-12-31 - radio teaser synchronization, alpha23 pending

Radio under lag 16/16 and garage-radio 10/10. Quick 49/50 including F7 and carswitch. Contact guest PID 86528 crashed after joining Forest 15, unchanged retry 12/12. Investigate UE4 crash 28E3705945D4633628B04E81C72AC58A separately.

## 2026-12-31 - fast F7 close and handback snapshots, alpha23 pending

Quick 49/50. F7 10/10 and carswitch 169/169, including delayed hinge loading and both door health values. Radio failed the guest DJ check. Earlier soak ended after guest HP rounded to 0.00 then recovered to 20 without a confirmed depletion sample. Collision push without guest damage once, next two runs passed.

## 2026-12-30 - wreck sockets and computer lights, alpha23 pending

Guest travel was reproduced after health reached zero. Preserve normal death. Both reload tests pass on slot 9. See NOTES for evidence. Wreck removal 9/9, journey 21/21, carswitch 169/169 under lag. Quick 48/50. Separate unchanged reruns passed carswitch 169/169 and F7 4/4. Monitor intermittent F7 close and forced hinge failure.

## 2026-12-30 - passenger fuel drain and fractional withdrawals, alpha23 pending

Quick 49/50. part-break left Trunk at 0/0 on both machines, unchanged retry 8/8. Monitor that and one soak return to RB_Garage. Journey 21/21 at 15 FPS and 120,40,1 before passenger change. Final soak with those settings passed 25/25 state checks over 74 rounds. Recheck on two PCs.

## 2026-12-30 - tank totals and late join status, alpha23 pending

Quick 50/50. At 15 FPS and 120,40,1, carswitch 168/168, gascap 5/5 and startflow 30/30. The cap readout is checked separately from tank state. The missing zs symptom was in the test reader. No save format change.

## 2026-12-30 - false guest exit on revisit, alpha23 pending

Gates, revisit and nextzone passed 43/43. nextzone passed 23/23 at 15 FPS with 120 ms lag, 40 ms jitter and 1% loss. Quick passed 48/50. Separate unchanged reruns passed startflow 30/30 and carswitch 152/152. Keep investigating intermittent missing host zs and phase 4 host GasCap fuel (20 vs 21.1 and 21.2 in two Quick runs). No tolerance change.

## 2026-12-29 - door replacement during a loan, alpha23 pending

Update both peers for door generation checks. carswitch now replaces the same door model in both directions and checks delayed damage, hinge protection and restoration. Passed 152 checks at 15 FPS with 120 ms lag, 40 ms jitter and 1% loss. Quick passed the door checks but flagged a fuel sample and a separate revisit failure.

## 2026-12-29 - fuel refresh and test diagnostics, alpha23 pending

A periodic FUEL snapshot could overwrite guest siphoning between polls. Replayed
1.25 after a change to 0.50 in the same frame and saw 1.25 before the fix. Mark
unchanged refreshes and protect unsent changes and requests for up to 3 s after
sending. Initial and changed host values still apply. Anchor 15/15, fuelcan 5/5
at 15 fps 120,40,1 and defaults. Both peers need updated scripts.
Boot diagnostics now retain client stderr. Gear sampling covers four seconds
frame by frame (60 samples under lag). Final Quick 49/50. Carswitch did not
observe the forced host hinge break at 120 ms, both final hinges intact.
Unchanged retry 150/150. Monitor this injection separately from real damage.

## 2026-12-28 - vehicle handover and repair, alpha23 pending

The 15 fps 120,40,1 entry-repeat reproduced 29.9 deg/98 cm after seating, before
the parked guard. All six hinges measured 0 cm. Preparing hinges a frame early
still failed round 12 and was reverted. Suppressing tiny pose writes alone also
failed once in 72. The 150 ms parked guard targets the measured vertical impulse
and pitch change. Use -Only entry-dive for the injected test, entry-repeat for
natural handovers. Three forced corrections passed. Natural runs after the guard:
36 guest entries under lag and 12 default, worst 0.4 deg/2 cm. Root cause remains
unproven. Check slopes and unrelated hits during handover on two PCs.
Wheel-repeat saw 6.37 deg on DoorsFR and 4.76 deg on an idle control. Confirm
both gearboxes in Park before swaps. Three lagged series after refit changes
passed 149/149 each, plus one default pass. Monitor real repairs and drops.
Quick 49/50 (contact boot PID), contact retry 12/12, borrow-disconnect 52/52.

## 2026-12-28 - owner-opened trunk, alpha23 pending

In two of three baseline traces the twin started local physics as the guest approached
an already open lid. Leave D5 on the owner's pose. Preserve direct taps and recheck
side-door simulation after AttemptOpen. Clear pending door actions on sync restart.
Quick 49/50 (seat-measure). Both normal and 15 fps 120,40,1 passed runover 11/11,
trunk 9/9 and cars 42/42. Verify real two-PC closing with guest underneath.

## 2026-12-28 - driver seat diagnostics

Two failures (default and 15 fps 120,40,1) showed the seated root moving from X 42.9
to 60.3 across samples. Average one second within the driver's region, discarding gaps
over 250 ms. No physical seat changes. Require front-left coordinates. Seat-measure
2/2 under lag. Final Quick 50/50, including runover 11/11, trunk 9/9 and cars 42/42.

## 2026-12-27 - sky sync, alpha23 pending

W snapshots every 125 ms. Preserve both cloud slots and check sender stamp and world
before applying time, preset or fog. Run tools/lua/lua54.exe mod/tools/weather-packet-test.lua.
Quick 48/50, range and startflow passed on retry. Six nextzone runs including Quick
passed paired lighting checks, 308 samples. Worst per-run P90 fog 2.7%, sun 0.6%.
Check dawn and changing fog over Steam. Local samples do not measure display settings.

## 2026-12-27 - gate and Tourist test setup

Read garage state and gate counters from one status line. Check both actors before a
Tourist push. Quick 49/50 (entry-spin Steam initialization aborted). At 15 fps with
120,40,1 range 12/12, startflow 30/30, entry-spin 5/5.

## 2026-12-27 - partner computer display, alpha23 pending

Optional DC field before WT carries owner clock and hex UTF-8 status twice per second.
Only the twin ZoneTime widget tick is disabled. cars passed 40/40 twice, including
04:17 and a marked guest status, host own unchanged. Confirm rendered colors and
clock movement on two PCs. Quick 49/50, runover lid low after placement (local/sky-lid.log),
10/10 on retry. Across eight nextzone lighting runs worst P90 fog 2.7%, sun 1.2%.

## 2026-12-27 - guest inventory guard, alpha23 pending

A7E4DF92, chan-n210359, Wilderness_Rocky_07. InventoryContainer occurs at offset 4248
in the exception thread stack and 4200-4232 in seven Dec 14 dumps with auto_construct_object.
Use matching main.dll and Lua. Check GUObjectArray and class before wrapping the value.
Quick 49/50 (revisit entered exit wait 5 s after import, chan-r043527). Sync 40/40 containers,
loot-live 15/15. Separate -Only nextzone x8 passed 184/184 without a new client dump.
This supports the guard but cannot prove the exact property or rule out other crashes.

## 2026-12-27 - scaled zone exits, alpha23 pending

Revisit chan-r043527 entered exit wait 5 s after playing, near the arrival gate.
The exact event was intermittent. A separate measurement found gate scale 4.41/10.07/5,
so a 500 local-unit allowance covered up to 50.35 m. Use world cm and avoid active exits
when relocating the guest. Revisit checks 4 m and 10 m on each axis at both visits.
Quick 50/50 including revisit 13/13, gates 6/6 and nextzone 23/23. Monitor fog P90
(5.2% on a focused run, 2% on Quick, threshold unchanged at 5%).

## 2026-12-26 - rear entry and Esc at session end, alpha23 pending

Run -Only ghostseat,backseat,exit-seated,esc,esc-closed,esc-late. At 15 fps with 120,40,1
the six scenarios passed 80/80. Door checks observe actual physics and count received commands.
esc-late injects an unpause after the stop. Confirm real Steam lobby departure with Esc and Continue
on two PCs. The earlier capture had a hidden menu before stop and does not establish a late unpause.

## 2026-12-26 - short Tourist sway, alpha23 pending

Run -Only range with and without -Fps 15 -Lag 120,40,1. The last check pulses a nearby live
guest body for one sample and requires one request, remote tilt and no echo. The old 100 ms
gate missed it. Keep testing natural kicks on two PCs, especially when an actor disappears.

## 2026-12-26 - nearby repairs and repeated entry, alpha23 pending

Use -Only wheel-repeat,entry-repeat -Fps 15 -Lag 120,40,1. Wheel and door slot transfers temporarily
point the manager at the receiving car. Do not switch controller, seat or driver for a part change.
Entry now needs 200 ms of continuous readiness before the existing four-second fallback.
On two PCs check acceleration after entry, equipment swaps, idle roll on three wheels and real dropped parts.
A door swap and three-wheel idle exceeded limits in separate earlier stress runs. Keep monitoring both.

## 2026-12-23 - hazard drift, partner visibility and late breaks, alpha23 pending

Run -Only anomaly,anomaly-real,session-net,knock with and without -Fps 15 -Lag 120,40,1.
HM includes optional sender seconds. Keep clocks local to their peer. Resting hazards are checked once
per second. Flight measurements start after ownership transfer on two local processes sharing a wall clock.
On two PCs verify a chase through a turn, an on-foot partner after zone entry and a shrub hit before streaming.
The forced hidden-actor test covers recovery only. The original intermittent startup miss remains unconfirmed.

## 2026-12-22 - fast part swaps, alpha23 pending

EQ polls every 400 ms. Preserve local inventory transfers before EX even on a repeated owner snapshot. Run -Only twin-equip -Fps 15 -Lag 120,40,1. Passed 33/33.
The reproducible late roll was a floating test car. Verify the original report on two PCs with
normal parking, including dropping a part between cars. No game physics changes.

## 2026-12-22 - late guest exits, alpha23 pending

Run -Only portal,portal-late,entry-repeat -Fps 15 -Lag 120,40,1. Passed 5/5, 8/8 and 2/2 on the local pair.
STRAY waits for the imported host exits before sweeping guest rolls. In a two-PC run compare the map markers
after 16 seconds and both storm locations. The car dip remains open (24 clean entries across two runs).

## 2026-12-22 - guest anchor confirmation, alpha23 pending

Quick 50/50. Early ARC, throw and confirmation passed 38/38 at each of
150/50/1, 450/60/1 and 900/100/2. Check on Steam with real throw and deposit
animations, including disconnect before confirmation. The test drives the
real grab but simulates immediate consumption through inventory and ARC calls.

## 2026-12-21 - simultaneous anchor grabs, alpha23 pending

Quick 48/50 including anchor-race and anchor. Collide and part-break passed
separately. Eight simultaneous claims passed at 0 to 900 ms. Still test an
immediate throw or ARC deposit before confirmation and real Steam play.
Use matching builds. The host adds an optional owner to U R|1.

## 2026-12-21 - guest zone import, alpha23 pending

Loot no longer keeps asset wrappers and queued player controllers across frames.
Eight sequential runs each of sync, nextzone and revisit passed. Quick 47/49.
Anomaly and seat-measure passed separately, loot-share 7/7. No new guest dump.
The historical CivCar and radiation event crashes remain unconfirmed. Keep the
README warning. See the latest NOTES entry for the evidence and offline test.

## 2026-12-20 - borrower disconnect, alpha23 pending

All three relay-cut scenarios passed with 120/40/1. Quick 46/49, then knock,
anomaly and carswitch passed separately. The ordinary first tap on return
missed once. Check live Steam reconnection, trunk contents and moving exits.
See CAR-TESTS.md. Next investigate guest zone import crashes.

## 2026-12-18 - late guest zone travel, alpha23 pending

Quick 47/49. Knock and collide passed on rerun. Both orders of travel passed.
30 successive host-first tests passed, including 15 with the guest trigger disabled.
For the two-PC test let the host leave first, wait in the old zone, then drive
through the gate in the guest's own car. Check for one load, both players and
both cars. Try a fast pass too. Frame checks now cover fast passes. Eight fast runs passed.
Quick 45/49, then knock, twin-radio, seat-measure and cars passed separately.

## 2026-12-17 - first tap and damage checks, alpha23 pending

Read CAR-TESTS.md for the current results. Eight successive carswitch runs
passed 150/150 each, including 48 single-tap entries and 16 automatic recoveries.
Earlier Quick 47/48. See December 18 for the late travel fix. Next test both PCs, including high-speed contact at
driver change, deliberate holds and disconnect while borrowing. No release tag.

## 2026-12-17 - two-car handovers, alpha23 pending

See CAR-TESTS.md for the matrix and two-PC checklist. Quick now includes carswitch.
Final Quick 47/48. Both 75/25/1 runs and 120/40/1 passed carswitch 126/126.
Preserve the distinction between current nextzone (23/23) and old leg-seated
(manual import leaves extras). Investigate intermittent anomaly takeover, impacts
during the hinge guard, first-tap door entry and borrower disconnect next.

## 2026-12-16 - alpha23 in progress, no release tag

49b48e6 covers collision timing and wheel repairs. 5d92d1b fixes the revisit check.
0056fa5 records the guest approach to foliage. See NOTES for collision experiments.
Latest Quick local/dec16-final passed 45/47. collide 9/9, twin-state 15/15,
part-break 8/8, knock 3/3 and revisit 11/11. Guest worst gap after import 376 ms.
local/dec16-retry passed anomaly 9/9 and seat-measure 2/2. Keep these intermittent
issues open. Next investigate hazard handover, initial seat measurement and a separate
multi-impact test. Do not treat retries as a single clean Quick run.

## 2026-12-15 - alpha23 in progress, no tag

0b7db8b records the owner request to omit Claude on future commits. ab47d06 covers
handback, doors and lid contact. 3f72b18 addresses late join detection and stale actors.
432542d updates weather and paired sampling. See NOTES for eight-run results.
Quick in local/dec15-final passed 45/47, including cars, runover, nextzone, startflow
and range. local/dec15-retry passed revisit 11/11 after a 9921 ms frame in Quick.
Next reproduce collide (guest health unchanged twice despite receiving momentum).
Keep the damage assertions. Check the intermittent hitch after the second import.

## 2026-12-14 - alpha23 in progress, no release tag

e0de911, d711391, b547c4f and fb7a525 cover delayed exit references, visit isolation,
vehicle input, impact alignment, fuel and item checks. See NOTES for measurements.
Quick 43/47 in local/dec14-final. Separate retries in local/dec14-retry passed anchor only.
Next investigate why door 1 is absent on the guest car in cars, including when it first
disappears. Check parking drift independently. Capture lid health and displacement around
the recorded hit and compare the nextzone initial light sample with paired measurements.
The earlier nextzone ProcessEvent crash remains unconfirmed. No eight-run stability claim.

## 2026-12-12 - alpha23 in progress, no release tag

On main: 4731151 and d9a503a from the November session, 89d8fc9 (lint launch failure),
2b588ff (profiling), 15b1ce2 (material array reads), 7bd2d6e (zone exit and stay-behind).
See the end of NOTES.md for paired layout timings and test results. Older pending/push notes
below are historical. The final Quick summary is local/dec12-verified/all-summary.txt (41/47).
The live all-summary.txt was overwritten by three targeted retries. Both exit tests passed.
Open: fuelcan, collide, drop-state, cars, revisit, intermittent client exits in startflow and nextzone.
Next: profile guest state/apply in revisit (24.63 of 31.9 ms/frame on retry), preserving event order
and twin detail. The 12 layout pairs matched exactly but the 152 ms s_layout spike remains.
Use perf-test only while no suite owns the games. No crash-rate claims from single reruns.

## Latest (2026-11-22) - perf: harness, the first measured baseline, what to optimize next
**Tooling committed in 2b588ff: `hitch.lua` (`M.part` + the F line's 8th field), `playersync/session/statesync` part labels,
`mod/tools/perf-test.ps1`, `mod/tools/cmds/perf-probe.lua`. Owner's priorities: smooth event bursts, profile deeper,
optimize the Lua tick; the twin-fidelity tradeoff is declined.**
First baseline (`local\instances\perf\20261122-165722`, quiet 40 s + burst 5 rounds, same zone on both sides), mod ms per
frame: host quiet 11.4-15.4 (fps 17-21), guest quiet 13.5-30.1, burst host 10.4-15.0, guest 13.2-15.6. So the mod's Lua
is ~28 % of the frame - the tick is worth optimizing, not only the rendering.
Where the money is: `p.apply` 3.6-4.6, `state` 3.0-7.5, `p.frame` 0.6-3.6, `p.send` 2.1-6.0, `session` 0.66-1.08. The
`session` tick is the SMALLEST of the five (~0.7-1.1 ms/frame): "optimize the Lua tick" in the narrow sense is the least
of the work. The costliest parts: `p.frame/twin` 2.4-2.7 (the twin's per-frame follow), `p.apply/car_equip` 1.1-3.0,
`p.apply/car_pose` 0.7-2.7, `state/t_frame` 1.4-5.5, `state/client_events` 4.66, `state/client_detect_step` 1.5-1.7,
`state/t_tour` 0.65-0.8, `p.apply/car_store` 0.86, `state/pass_begin` 0.59. No O line in the baseline burst: the apply
slice (1f1621f) removed the old 357 ms apply spike, nothing crossed 30 ms.
Two fixes made while profiling: `Hitch.part` accumulates in SECONDS like `M.spent` (the modules measure ms at the call
site and must pass `ms/1000` - the first baseline read the parts 1000x too big), and `playersync.timed()` records a part
only for sub-phases, so the loop's own call no longer crowds the real phases out of the top 6.
Harness lesson: `perf-test.ps1` stops every `PenDriverPro` process at start, so running it while the suite owns the
instances killed a suite game and invalidated that run (the perf run itself died with "GAME DEAD"). It now refuses to
start when a game is already running unless `-Kill` says the instances are ours.
Measured-no-gain, dropped: the `Default__KismetMathLibrary` cache (StaticFindObject on an existing path = 0.00 ms),
writing `status.txt` only when it changed (~0.03 ms/frame). Per call: FindAllOf by class 0.30-0.70 ms, FindFirstOf
0.30-0.45, StaticFindObject on a missing path 73-80, a widget check 0.00, `carInExit` per gate 0.05-0.15, native `nfind`
6.5-10.0, `FindAllOf("Actor")` 9.9-11.6, `status_write` 1.20-1.35, `control_read` 0.05.
Next: the deeper run (the sub-phases of the top calls, the burst O lines, the extended probe), then one optimization at
a time, each suite-validated and compared on the same work - candidates: the pooled parse table in `applyTick`, the
channel-file read per frame (`state/receive`, `apply_read`: a syscall pair ~1.2 ms per call), the cached component and
door path lists in `twincar` (`watchEquip`'s `contents()` slot scan), the per-frame re-applies (`eq_lights`, `car_pose`),
throttling the guard scans in `session` (keep the every-tick map-flash proof), smoothing `p.send` and `state` bursts.
Both November fixes are now on main. Ask the owner before any tag/release.

## Latest (2026-11-22) - the guest's junction map: answered inside the game's own call
**Commit: d9a503a - session.hookExits calls the same handler in BOTH hook positions; M.mapFlash (status flash=) proves
no frame showed the map; nextzone-test steps 1 and 2 check flash=0 and that no close came from the tick.**
The owner's wish: at the exit the guest gets the loading screen at once, not a brief junction map. The old code answered
the game's `Open Map UI` from the second hook position, which UE4SS does not call for these paths (the first position's
return counts, and the callback runs after the body), so the map survived one drawn frame until `gateTick` closed it.
A pre-hook cannot skip a void Blueprint body, so the answer must be a close inside the same call - which is what both
positions now do. Measured run (nextzone, 2026-11-22): 23/23, the guest's map closes are "map closed (hook first)" at the
drive-out and the exit, flash=0, hookpos=3/0 (the first position fired three times, the second never). The check itself
first failed for a PowerShell reason (in argument mode
`(MapFlash $cchan -eq 0)` passes `-eq 0` as extra args, so `[bool]0` -> FAIL); conditions must be `((...) -eq ...)`.
Full write-up: NOTES "Guest exit map: closed inside the call that opened it", FIXED-BUGS 2026-11-22. Quick suite after
the fixes: green, the only failure the known twin-radio sound flake (14/1, "guest: its own break stopped"). Next: the
perf work (below) - the harness `mod/tools/perf-test.ps1` and `mod/tools/cmds/perf-probe.lua` are written, the first run
and the tick's per-part labels (Hitch.part + "s.<part>") are the next step.

## Latest (2026-11-22) - guest-only leech spawner bubbles are swept
**Commit: 4731151 - STRAY.BASES gained BP_Hazard_SpawnBubble_Leech_Malfunction_C (30 s grace).**
Friend two-PC test (Forest_07, 2026-11-20): the guest generated its zone with its own RNG, so its extra leech bubble
survived the import cleanup - it is a spawner, not a BP_Base_Hazard_C, and cleanup removed only
BP_Hazard_MalfunctionMine_SuperCharger_C. The leeches latched onto the guest's car, and the stray sweep destroyed them
(no host key), while the bubble kept respawning them: an anomaly the host never had. FIX: the sweep covers the bubble
spawner too (30 s grace, longer because the host's zone may map the same spawner). Live validation pending:
anomaly-test (the quick suite) in a zone that has leech bubbles - friend's Forest_07 report is the reference.

## Latest (2026-11-22) - dropped parts keep their damage state on the other side
**Commit: 3650e05 - Fix dropped parts keep their damage state on the other side.**
The owner's two-PC friend test (2026-11-20) found that a broken headlight the guest sawed off and threw on the ground
arrived INTACT on the host. Root cause: a world item is spawned from its archetype alone (full health); the ES part-state
line covers only EQUIPPED slots, so an unequipped/dropped broken part has no health sync. FIX: the item's health, break
bar and status effects ride as their own tab field on the client's DROP request and on the host's direct-drop S row,
never inside the W| spec (health drifts from own physics so exact compare would never match). The host applies it before
the S goes back; the client applies it when it spawns or adopts a fresh copy. Added the drop-state test to the quick
suite and the loot-share helper commands for testing. Validating on sync/interact/loot-live/loot-share/anchor/car-store/twin-state/nextzone/paint/knock.

## Latest (2026-11-21) - next-junction split fixed (friend two-PC test); perf diagnosed
**Commit: 646ad4d - session.lua coverWanted excludes "zone: at the exit"; nextzone-test step 4 (slow save).**
Friend two-PC test on alpha22 (reports local/reports/friend-20261120/{host,guest}; timeline in channel/hitches.log).
CRITICAL: going to the next junction, the guest reached the zone exit before the host; the host's 4.5 MB zone save took
~23 s over Steam. coverWanted's wrong-world lift (WRONG_WORLD_S=10) fired while the guest legitimately waited in the OLD
world for the host's NEW one ("zone: at the exit" was not excluded): the cover lifted, the world unpaused, the car rolled
out of the gate, zoneExitTick cancelled the follow after 4 s outside - the guest stayed in the old zone, the host went on.
FIX: exclude "zone: at the exit" from the wrong-world lift (the mismatch is expected there); the cover stays dark and the
world paused (coverPause already pauses it), the car stays in the gate, the guest waits (SAVE_WAIT_S=90) and direct-loads
the host's zone when the save arrives. nextzone-test 19/19 + new step 4 holds the guest's zone-save inbox file >10 s
(background job) and asserts the cover stays dark / the guest follows on release. The guest's brief junction-map flash at
the exit is separate polish (the mod's post-hook closes it); the owner wants no map at all - immediate loading screen.
PERF diagnosed (owner priorities: smooth bursts, deeper profiling, optimize Lua tick; keep twin detail): hitches.log F/O
lines - host 35 fps / 28.9 ms frame / mod 4.53 ms, guest 45 fps / 22.6 ms / mod 4.29 ms (garage 60-89 fps, mod ~0.4). The
Lua tick is only ~16 % of the frame; the fps drop is mostly rendering the replicated world (full twin car 124-130 actors,
~799 imported actors). Recurring stutters (O lines >=30 ms): players apply 235x avg 48.6 max 357 (applyTick parses the
whole queued batch at once), players send/s_layout/car_equip max ~100, state t_frame/client_events max 85. One-offs: zone
save 809, twin spawn 281, phase loot 287, load gaps to 10 s. Plan: cap the per-tick apply batch with a leftover buffer
(events in order, poses coalesced), spread state-event bursts, optimize hot parse/serialize paths - one at a time with
suite validation. DONE (commit 1f1621f): playersync applyTick processes a slice (300 lines, more past a 5000 buffer) and
buffers the rest in TD.pendingLines in order; late poses skipped by the interpolation, events keep order, buffer reset on
a new world; stored on TD (playersync main chunk at Lua's 200-local limit). Smooths the rare bursts (steady apply ~1.25 ms
unchanged). Validated sync/interact/players/loot-live LOOT PASS, twin-state 15/0, collide 9/0, nextzone 21/0, anomaly 9/0
(the 8/1 gap-200 was the documented pose-lag flake). NEXT: state-event bursts (statesync already budgets CLIENT_BUDGET_MS=2
client-side; host pass_begin ~84 ms spikes are inherent tracking), Lua-tick hot paths (small gains). Steady ~35 fps is
mostly rendering the replicated world - not raised without a fidelity tradeoff the owner declined. NOTE: a rare CivCar
loot-application zone-import crash (known open, dumps 11A0C582/D369E7D9) aborted one nextzone run; unrelated to these fixes.
Harness for the perf work: `mod/tools/perf-test.ps1` (two games from the advanced save, a quiet window with nothing
happening, then a bot-action burst; the F lines per window, both runs written to local\instances\perf\<time>\perf.log so
a before/after pair is judged on the same shape of work) and `mod/tools/cmds/perf-probe.lua` (ms per call for each lookup
the tick does). Hot paths read from the code: playerMenuOpen (FindAllOf of the menu widget, up to 3 calls per tick),
carInZoneExit (FindAllOf of the exits + StaticFindObject of the Kismet math library per gate), garageExit (the same
FindAllOf again), coverPauseTick (StaticFindObject GameplayStatics + FindFirstOf the controller), writeStatus (3 syscalls
every tick), the per-frame coverFrame loop; the cheaper route for a world walk is the native fast path
(spawnsync.nfind with a tag). The tick's parts are now separate labels (`Hitch.part`, `s.<part>` in the F line), so a
quiet window shows which lookup the tick pays for.

## Before (2026-11-20) - back-seat exit by the in-car E fixed (live joint test)
**Commit: d16ba98 - playersync TD.backSeatExit + GetFLDoorAngle pre-hook; backseat-test in-car E coverage.**
The owner's live two-window test (garage, reference saves, channel chan-manual-20261120-a) found the alpha22 back-seat
exit fix did not hold: exiting the own car's back seat by the in-car E opened the driver's door together with the back
door. Root cause: the game hardcodes the front-left (driver) door for the in-car exit and opens it with a physics
impulse; alpha22's rotation hold lost to the simulating mesh. The ExitDoor-highlight test path did not reproduce it
(the owner exits by the in-car E, carInteract). Safe fix found by live experiments (NOTES "Live two-window test:
back-seat exit STILL opens the driver's door"): hold D1 shut with the game's OWN AttemptShut (~10 ms) for the exit
window + a PRE-hook on BP_CarPart_Door_Base_C:GetFLDoorAngle returning 90 for D1 during the window, so the game's exit
safety trace does not treat the shut door as a blocked exit (which fades to black). The back door opens for the exit.
Owner confirmed the fix works in the real build. Remaining imperfection (documented in README Known issues): D1 twitches
~8 deg / 0.25 s from the game's open impulse before AttemptShut brakes it - the safe floor; zero is unsafe (kinematic
breaks/destroys the door, physics velocity setters crash, target-angle/rotation holds leave the impulse twitch).
backseat-test gained an in-car E exit section (angle1 < 12 allows the twitch). Failed approaches recorded in NOTES.
UE4SS lessons: POST-only hooks (pre=nil) do NOT fire here - use PRE hooks; a pre-hook return overrides only the return
value, not a void body; hook params are Param userdata (:get()). Restorable saves before state-changing probes:
local/advsave/coop-backseat2-host.sav / -client.sav.

## Before (2026-11-20) - live-findings fix round
**Commit: 0b2e415 — four verified fixes; 7baf7f4 — Mechanic UI.** GenericBar's Blueprint
read the manager's local equipped-car state despite a correct twin Current Instance. UMG hooks accepted but never
fired (fixed=0). TD.mechanicUITick now updates only twin items directly from Current Instance every 100 ms; own-car
native UI is untouched. Real Scrapper-hit regression twin-state 15/15 (health 0, break 40), plus native/twin
screenshots with matching red bars. Quick-suite plus reruns are green except the known unrelated cars 38/39 bot/physics
flake. Alpha22 ZIP built locally (8.8 MB), install-test 10/10; tag v0.1.0-alpha22 is authorized and is the next step. Earlier four fixes:
- Installed item ActiveEffects sync through ES field 8 and EF repair/driving return (SE_Cracked / SE_FlatTire included);
  all 14 non-UI twin-state checks pass headless and graphics.
- Exact-match world-item adoption within 50 cm plus immediate authoritative S for guest DROP: interact LOOT PASS,
  no previous client-only wheels; loot-live 15/15 and revisit 11/11.
- BP_WorldManifestation_Anchor joins normal DROP/S/D replication; anchor-test 14/14 (throws both ways, ownership,
  original GRAB, ARC and fuel).
- Own back-seat exit holds the visible driver's mesh rotation and omits D1 from the outgoing pose briefly; physics
  remains the game's. backseat-test 19/19, local and remote D1 angle 0, no hidden frame, correct rear exit.
Full evidence and failed variants: NOTES "Fixes from the owner's live findings". No release/tag.

## Before (2026-11-19) - owner-driven two-window test, findings recorded, fixes pending
**No mod-code fix from this session is committed yet.** Two graphics instances used reference garage saves and the
manual channel `local/instances/{host,client}/chan-manual-20261119-194349`; action audit captured the owner's real
inputs. Both game processes are now stopped. Detailed object-level evidence is at the end of NOTES in the sections
"Live two-window test"; the findings are:
1. Cracked glass and flat installed tires share one missing mechanism: item status-effect sets are not synced by
   twincar ES (SE_Cracked_C / SE_FlatTire_C; include initial state and removal after repair; detached items too).
2. The red break-health bar DOES reach the right twin (h=0, k about 1.4, breaking=true), but mechanic UI reads the
   guest's local own-car item. Fix the selected-car widget binding, not the k sender. Probes must use Twin.isTwin:
   CarManager.NewCarActor switches and can reverse naive OWN/OTHER labels.
3. Four load-time guest-only spare wheels survive because the stray sweep names only BP_WorldItem_C and excludes car
   items / near-player objects. A detached-then-harvested Basic wheel also leaves a separate unmapped local guest
   actor after all S/D queues drain. Fix without deleting genuine dropAsked items; add detach -> Scrapper regressions.
4. Own back-seat exit still animates the driver's door. TD.backSeatExit deliberately hides its mesh for 2.7 s and can
   reveal it open: replace the visual workaround, do not extend the timer; test visibility / mesh pose every <=50 ms.
5. Guest anchor throw is not sent: BP_WorldManifestation_Anchor_C is a valid serializable item/root but
   CoopSync.matches=false (PATTERNS only has BP_WorldItem), producing drop_unmatched. Add it to item collection and
   test throw both ways / re-pickup. Ownership contract: only the grabber's local hands/inventory get the anchor;
   the other screen may show it only in the remote puppet's hands. Current host inventories have zero anchors.
6. Owner's standing safety instruction: make separate restorable saves in BOTH copies before potentially crashing or
   state-changing diagnostics. In this session read-only probes needed no saves; slot 8 was saved before giving items.

**Resume point before item grants, already inside Wilderness_Forest_15:** `local/advsave/coop-preitems-host.sav` and
`local/advsave/coop-preitems-client.sav` are byte-verified 20:25 saves before the 20:28 item grants. Host odsave8 was
automatically overwritten at 21:20, so the preserved host copy comes from its exact automatic
odsave8-backup-2026.11.19-20.25.19.sav (789487 bytes), not the later odsave8. Guest odsave8 was still the 20:25 save.
Keep both resume files unchanged for future tests. Basic items were then granted and count-checked; those later items
are NOT in this resume point. The live findings docs are currently uncommitted.

## Before (2026-11-18) - player action audit
**Commit: 346623f**: audit.lua (new) + audit-test.ps1 (new, in the quick suite), config/hooks/
session/playersync/statesync/menu/CoopDev + localization + collect-report + start-zone.
Opt-in (`audit=1` in config.txt or F7 -> Debug "Action audit"): audit.log records key down/up, Command Interact,
doors, seats, drive hand-overs, loot requests and session changes with world/role/state. CoopDev records bot actions too.
The report includes audit.log/.1/.2; a real ZIP was inspected and contains all three. Startup bug fixed: audit initially
called CoopSync.worldName before the first UWorld (construct_fname crash); it now reads only S.world, assigned at the
session tick. start-zone cleans the same tag's stale processes and CrashReportClient on startup/failure. audit-test 4/4;
lua-lint 234 files, PowerShell syntax and diff checks pass.
Focused rerun: runover 8/8, nextzone 19/19, instability 8/8, part-break 8/8, backseat 17/17; no Steam aborts and no
nextzone crash this time. OPEN: interact (two client-only wheel world items), seat-measure 1/2 (first x=49.2 vs >=50),
cars 38/39 (own car moved 11), revisit 10/11 (guest 26.4 ms total). See NOTES "Action-audit validation".

## Before (2026-11-17) - direct host drops, second-visit adoption and paint caches
**Commit: 3d9f570**: statesync.lua + revisit-test.ps1 + CHANGELOG + NOTES + FIXED-BUGS.
The host's new drop is sent directly now / +0.3 / +1 s instead of three root rescans (loot-live 15/15, 405-427 ms).
Runtime S adopts an existing same-class actor within 50 cm instead of spawning a duplicate; adoptPredicted only scans
actual dropAsked items. Failed approaches are documented and reverted: a full per-frame collect index, cached-only weak
resolve (two matching experimental CivCar crashes), tint-property-only skipping (paint-test 23/102), explicit constraint
frames and once-per-mesh door reseat. Normal Sync.deref and mandatory SetPaint are retained.
CoopSyncPaint.pal / tintCls reset on every world start: paint 2/2 and startflow 30/30 x8, no new dumps.
Full quick suite: all tests passed except drive (brake speed 50, threshold <50), cars (3 known bot/physics failures),
entry-spin (residual 21.8 deg nose dive on a repeat entry) and revisit (total frame budget; state 4.26, players and
session still over). The residual nose dive is OPEN: three new hypotheses were disproved and reverted; the previous
"fixed" claim was too strong. See NOTES "Live drops..." and "Residual nose dive...".

## Before (2026-11-17) - nose dive reduced; test launcher checks Steam / DLC
**Commit: 5e20e9e**: `twincar.lua` + `playersync.lua` + `game-args.ps1` + `start-zone.ps1` + `entry-spin-test.ps1` +
`run-all-tests.ps1` + CHANGELOG + FIXED-BUGS. The nose dive was reduced by re-seating the twin's shut door hinges before
physics starts and leaving a driven twin's doors to the game. `TD.entrySettled` waits only for mod-driven door
animations. Final entry-spin-test 5/5: all 12 entries succeeded, worst 0.3 deg / 1 cm; it is in the quick suite now.
The harness parks between rounds, requires every entry and uses the real camera highlight for another player's door.
game-args auto-starts Steam; start-zone checks Steam + PDFeature_Fig before loading. Cold-Steam smoke test PASS.
NOTES "The nose dive fixed" and "Test launchers". Current alpha: 0.1.0-alpha22 (being prepared).
The valid full quick suite was 33/44. Reruns recovered knock, twin-equip, twin-ctl, instability, esc, f7, runover
(8/8) and startflow (30/30). Current cars 38/39: only step 9 moved 8; the A/B run on HEAD also failed step 9
(moved 11), while all doors stayed in the current run. Still open, not regressions of this patch: loot-live's host
drop took 1.8-3.2 s (known before this patch), and revisit's frame-cost checks vary widely under load. One startflow
run died in state ev VP after the late join (hash 971387F09E1673DE36528E1F74FB68ECEFBFAFB4); the rerun passed 30/30,
so the rare paint crash remains open. See NOTES "Validation of the nose-dive / Steam round".

## Before (2026-11-15): nose dive narrowed (not fixed), dive-probe.ps1 added
See NOTES "The nose dive at a hand-over to the driver (2026-11-15, not fixed)" and the follow-up section.

## Before (2026-11-07) - the project is on GitHub: https://github.com/AledarWay/PacificDriveCoop (public)
C:\PacificDriveCoop is the git repo (main). Not in it: `local/` (saves, dumps, reports, builds, ue4ss-src) and
`testgame/`. The native build moved: CMake tree `mod/native/` (build.bat finds MSVC via vswhere), build dir
`local/native-build` (was local/cppbuild); the UE4SS release files the zip needs are in `mod/vendor/ue4ss`; the UE4SS
commit is `mod/native/ue4ss-commit.txt`. CI `.github/workflows/build.yml` (windows-2022): clones RE-UE4SS + submodules
with the secret UE4SS_TOKEN (classic token of the owner's Epic-linked account, for UEPseudo), runs mod/native/build.bat
and build-alpha.ps1 with the newest CHANGELOG version. Push to main -> zip as a workflow artifact; tag
`v<version>` (must match CHANGELOG) -> a GitHub pre-release with the zip. Publishing a release = ask the owner first.
Texts: one file per language, `mod/CoopSync/Scripts/lang/<code>.lua` (keys; en.lua = reference, ru.lua complete),
`L(key, ...)` in loc.lua; NOTES "The texts: one file per language". CHANGELOG has "0.1.0-alpha21 (being prepared)".

## Before (2026-11-05): alpha 20 built, the owner tests it
`local/release/PacificDriveCoop-0.1.0-alpha20.zip` (install-test 10/10): all 18 items of the owner's alpha 19
report (NOTES "The owner's alpha 19 test" and after). The full suite and its reruns: NOTES "Alpha 20 built". Open:
the guest/leg-seated "extra" right after the test's import (alpha 19 fails the same), two rare guest crashes on
entering / following into a zone, the dash's overall status text / clock, extra 0,0 portals. Next: the owner's
alpha 20 report.

## Before (2026-11-04): the owner's alpha 19 report worked through, alpha 20 next
The owner's 18 items (report local/reports/a19-owner-1): NOTES "The owner's alpha 19 test (2026-11-03, two copies
on one PC)" and the entries after it. All 18 done and tested (item 12, the dash, with a graphics run:
COOPTEST_GRAPHICS=1). Still open: the dash's overall status text / clock (this side's), extra portals at 0,0 on the
guest, the host's BP_Boon_LootCreature_C missing on the guest. CHANGELOG alpha20 "being prepared" lists the changes.
Next: the full suite, then build-alpha 20 (ask the owner before sending / publishing).

## Before (2026-11-03): alpha 19 built, the owner tests it
`local\release\PacificDriveCoop-0.1.0-alpha19.zip` (install-test 10/10). The full suite on the zone save and its
reruns: NOTES "The full suite on the zone save (2026-11-03)" - the test fixes (session drive-out, the sleeping car
after a teleport, write retries) and what stays open: the guest's game dying on the way home (3 of ~9 runs, a Lua
call on a freed UObject in a game-thread loop; trace.lua + trace-on.ps1 are there to catch it), extra portals at
0,0 (sometimes), ghostseat-old (the ghost path no game uses). Next: the owner's alpha 19 report.

## Earlier (2026-11-01): towards alpha 19 (the owner's alpha 18 test, two copies on one PC)
The owner's 40 findings + wishes: NOTES "The owner's alpha 18 test, two copies on one PC" and "Alpha 18 findings:
causes and fixes so far". Done (not built yet): the zone through the host's save integrated in the session flow
(startflow checks it, also on a late join), garage controls / lobby pause / stuck net error / guest's map look-only
(OnPlannerInteractionClicked bindings parked, mapsync checks it), localization (loc.lua + loc-check.ps1 in lua-lint,
tests force COOPSYNC_LANG=ru), the mod's own <chan>/coopsync.log, the car watch (status cars=/extra=, EXTRA CAR log
lines), status zs= / twins= / mapblock=, English scripts / README / CHANGELOG, TwoGamesTest.bat + ReportTwoGames.bat.
Also done: the "Кооператив" checklist under the driver's checklist (checklist.lua), the menu's info rows as text,
items 8 (late-join car clash), 29 (trunk), 32 (loot window), 33 (slot). Quick suite 23/24 before the last batch;
after it: startflow 23/23, mapsync, menu, esc, f7, session-net, interact, loot-live, car-store PASS. Not built.
Open: the guest's duplicate own car never reproduced (the "removed twin" in tests was a GC leftover; the car watch
logs EXTRA CAR lines for the owner's next test); items 10-28, 30-31, 34-40 need live checks.
Cars and world round (owner chose "cars and world first", 2026-11-01; NOTES "Alpha 18 items: cars and world, live
checks"): the world after the zone save matches ~99% (world-digest.lua + world-compare.ps1; only prefab rolls differ);
item 34 fixed (one shared mirror MID for every car: each car's mirror slots get their own MID / own capture target,
twincar _mirrorDoors; startflow checks mirror-rt.lua); items 13/19 (exit outline on the seat's own door,
TD.placeExit); item 10 (the host on its own back seat, TD.ownEnter, cars-test step 10; the test bot obeys the same
back-seat pedal gate as wheelFrame - with real keys not checked). Not reproduced: 21, 25-28, 35. Not looked at yet:
11, 12, 14, 17, 22, 23, 24, 30, 31, 37, 38, 39, 40. Quick suite after this round: 19/24 PASS at once; cars / contact
/ collide / anomaly (guest crash in the engine tick, new stack hash C11D81F1E410) rerun separately: anomaly, contact
PASS; collide 8/9 (slope at the test spot, not the mod); cars 24/25 (only the known step 6 lid flake) with step 8's
item 11 / 12 checks and step 8b (skipped: the test guest car has no driver's door - OPEN: no way into a car without
one, NOTES "Quick suite after the cars / world round").
Then (2026-11-01, NOTES "Item 39: anchors and the ARC"): the other's car's doors no longer break the own car's
(twincar muteDoorBreak / rejoinDoors; cars-test step 8b drives the guest's car by the host), items 24 / 17 (shut from
this side), drive-test brakes instead of coasting (the old "not stopped" flake: a downhill road). Item 39: grabbed
anchors sync (lootsync R|0/1, GRAB) and ARC deposits are repeated on the other side's ARC (GOB; charge about equal,
rolled per anchor); new anchor-test (owner's save copy) 7/7, in the quick suite. Not checked with a real hand deposit
(the hook is on the Gobbler's AddingAnchorCompleteLogic). Item 40 (2026-11-02, NOTES "Item 40: the exit home"):
exit portals in the spawn list, the ARC pick (storm manager "Select Exit Portal Actor") synced both ways (EXIT), the
closing storm follows on both; portal-test 4/4 in the quick suite. Guest crashes seen on the sync-test import of the
owner's save (three hashes, NOTES). Items 31 / 38 (NOTES "Items 31 / 38: knocked and kicked objects"): statesync
KNOCK replays each side's breaks / kicks on the other's copy (class + place); knock-test 3/3 in the quick suite.
Item 37: fuel barrels' fuel synced (statesync FUEL; anchor-test step 5, 10/10). Next: item 23 (anomalies), then
the cars (14, 22, 30, lid).
Owner's decisions (2026-11-02, work on alone): order 40, 31, 38, 37, 23, then 14, 22, 30, the trunk-lid damage;
knocked / kicked objects (31, 38) synced SMOOTHLY in real time (host drives, guest follows), not end state only;
when all are done and the full suite passes, build alpha 19 myself (CHANGELOG, zip, install-test, send the zip);
a stuck item: about half a day, then NOTES and move on.
Test pitfall: a bash `tail -F` on all-progress.txt locks it for run-all-tests (Add-Content fails) - don't.
Then (2026-11-02): items 23 (range-test: saws / geysers / tourists), 14 (part wear: twin-state 1b), 22 + 24 lid
(runover-test), 30 (smooth doors + hood: cars-test 1b) done - all owner's items now worked through. The tests moved
to the zone save (owner: "move the tests to the new mechanism"; NOTES "The tests on the zone save"): sync-test
-GuestJoin = host's ZoneSave.hostSave + guest's guestLoad + import; -OldZone / -NoImport. That found a real bug: a
save from further in the game (FText / bytes / int64 values) did not splice ("ERR host tree") - save.cpp fixed,
main.dll rebuilt. run-all-tests -Only a,b through powershell -File ran nothing - fixed. Quick suite on the new setup:
23/30 at once, cars / contact / twin-equip / mapsync / f7 PASS on rerun; runover's lid fixed (car rolled away; lid
bounce); range: the headless host's world sometimes paused by its own pause menu (cause open, test closes it).
Next: full suite, then alpha 19 (CHANGELOG checked, build-alpha, install-test, SendUserFile).

## Earlier (2026-10-31): alpha 18 built (native cars) - the owner tests it
**Alpha 18 built** (`local/release/PacificDriveCoop-0.1.0-alpha18.zip`, install-test 10/10): native cars (the
default; NOTES "Native cars: probes" ... "Native cars are the default"), the alpha 17 leftovers, low-fps / lag fixes,
two copies through the CoopNative Steam-restart patch. The owner chose "Альфа для теста" before the zone-through-save
integration (owner's plan step 2: still to do - "Ожидание хоста", buildings, host loot UI, duplicate guest car).
Ask for BOTH report zips after the test. Check by ear / eye: the door animation entering the own car, the passenger's
exit, driving the other's car.

## Earlier (2026-10-29): the owner's alpha 16 test fixed, alpha 17: the owner's alpha 16 test fixed, alpha 17 next
The owner + friend tested alpha 16 (15 problems, a guest crash). All analysed and fixed except the noted ones: NOTES
"The owner's alpha 16 test with the friend" (findings, fixes, why the tests missed them). Big ones: Lua heap crash =
UE4SS keybind thread race (keys now polled: hooks.lua CoopSyncOnKey + CoopNative_KeyDown), zone start (map published
on the host's arrival), own-car exit door (the game's lookup took the twin's door), the twin's slot spots / manager
bindings acting on the local car, driving the other's car (owner out: vehicle controller inputs), animated exit from a
twin, paint (EP), wreck trunks (contents both ways, pried / opened state), world doors (DS), radio clock / DJ stop.
New: cars-test (quick suite, 16 checks through the game's input paths), loot-live steps 6-8, startflow timing check,
"Две копии игры.bat" (two copies on one PC, local link; not run on a real install yet). **Alpha 17 built** (2026-10-29, `local/release/PacificDriveCoop-0.1.0-alpha17.zip`, install-test 10/10); every quick test passed in its last run (cars 16/16, loot-live 14/14, twin-ctl 26/26, collide 9/9 x2). Owner to test again with the friend: ask for BOTH report zips.
After alpha 17 (in the code, not in a build yet): the twin's trunk box showing the own trunk = the game's
RefreshTrunkInventory (hooked, car-store 17/17 with step 1b); the own door flags after riding restored from the real
doors (cars-test checks it, 17/17); the twin's door swinging open during the own exit investigated, not fixed (NOTES
"After alpha 17: the leftovers"). Then low fps / lag tests (NOTES "Low fps and lag tests"): run-all-tests -Fps 15 /
-Lag 150,60,1 (COOPTEST_FPS sets t.MaxFPS from session.lua); fixed: pried trunk and world-item pick at 15 fps (live
hooks), a late join stuck at 15 fps (re-join after 30 s; cause not understood), duplicate wreck part under lag (NACK
DETACH, untested path); two-games.ps1 starts the copies through a junction (the owner's copies restarted through
Steam) - fixed script sent to the owner for alpha 17. Next: the owner's report on it, radio measured, soak / death.
Two copies, 2nd try (2026-10-30): the junction did not help either - the owner's game log: "Restarting within steam,
exiting..." from the game's PlatformIntegrationSteam (SteamAPI_RestartAppIfNecessary) despite steam_appid.txt /
SteamAppId. Now two-games.ps1 sets COOPSYNC_TWO_GAMES=1 and CoopNative (start_mod, ~1.2 s before that call) patches
SteamAPI_RestartAppIfNecessary to return false (UE4SS.log "two games: Steam restart check answered 'no'"; checked
here, Steam still logs in). Not built yet; the junction code removed (the script rmdirs an old link).

### The owner's plan after the alpha 17 test (2026-10-30) - do in this order, alpha 18 only after all of it
The owner's alpha 17 findings (verbatim list in NOTES "The owner's alpha 17 test"). Order set by the owner:
1. **Zone reproducibility from the game's own save** - DONE (NOTES "The game's own zone save vs our sync",
   "Prototype: the host's zone through the game's save"): the save format is parsed (save-dump / SaveTree.cs /
   save-diff), our sync misses building variants + per-actor rolls, and the prototype works: the guest's departure
   save + the host's Map (save-splice.ps1) -> UserLoadGame -> the host's exact zone (1945/1954 matched), home works.
   The owner chose this way. Next: its integration (NOTES "Integration plan") as the core of step 2.
2. **Zone / start fixes**: loot UI opens on the host when the guest searches a container; buildings / abandoned
   houses misplaced on the guest (interiors standing outside); no junction map for the guest at departure - a loading
   screen "Ожидание хоста" instead, held until the guest is connected and synced (measure where the zone wait goes);
   a duplicate guest car on arrival (floating; three cars on the guest, two on the host).
3. **Cars rebuilt natively** (owner: too many workarounds; use the game's own interactions, only share the cars):
   audit every car workaround, design around the game's single-car assumptions (BP_CarManager_C.NewCarActor etc.),
   then rebuild. Findings to cover: no door-open animation entering the own car; driving the other's car is jerky
   and the own car drives along with it; controls / wheel repeat / "brake held" breakages; the key starts with one
   press (must be held); passenger exit from the other's car: door keeps animating, never shuts; camera stayed in
   the car after a passenger exit; passenger exit must need aiming at the door + E (now E anywhere, a teleport).
   **Started 2026-10-30** (owner: "Сначала машины" - cars before the zone integration): probes + design in NOTES
   "Native cars: probes". The levers: manager.NewCarActor + BP_Controller_PlayerCar_C.PlayerCarReference (the in-car
   input goes there, not to the manager) + the manager's delegates bound to one car at a time + the driver's side
   simulates the car. Tools: cars-test -SetupOnly -NoMute, cmds/native-car.lua, CoopNative_Trace* (trace.cpp).
   **2026-10-31: native is the default** (NOTES "Native cars are the default"); the whole quick suite passes native.
   **State (2026-10-30 evening)**: built behind `CoopSyncNative = true` (nativecar.lua + playersync TD.native*;
   cars-test turns it on, all other tests run the old mode). cars-test 19/19 now (2026-10-30 night); the open items are the last NOTES
   entry ("Built ... behind CoopSyncNative"): twin doors opened here keep simulating, the guest's exit door at the
   host, the twin's driver door not highlighted, driving the other's car (DV / VD) untested.
4. Then alpha 18 (with the leftovers / low-fps / lag / two-copies fixes above).

## Earlier (2026-10-27): the twin rework, stages A-E done, in alpha 13
**Alpha 13 built** (`local/release/PacificDriveCoop-0.1.0-alpha13.zip`, install-test 10/10, symbols in
`local/release/symbols/0.1.0-alpha13`): stages A-E below. Quick suite after stage E all PASS (drive on rerun).
The owner tests later with the friend: ask for BOTH report zips (alpha 10-13 untested in a real game).
The owner's focus: "the two cars, fully working" - the other's car like the own one, natively. Done since alpha 12
(NOTES "Twin rework" ... "stage C"):
- **Stage A, equipment**: the twin has its own named container (clean spawn), its parts are the game's own from the
  owner's items (EQ / EX lines); taking parts off / putting on works with the game's own E (twin-equip 10/10).
- **Stage B, part state**: health / fuel / battery (ES / EY lines; only increases go back to the owner) (twin-state 9/9).
- **Doors**: the alpha 12 "teleported into my car" found and fixed - the game's own E at the twin's door entered the
  OWN car and broke the owner's real door off. The twin's door handlers are unbound (UE4SS delegate GetBindings /
  Remove), the mod gets the press from the highlight; stray parts restored (ghostseat 23/23).
- **Stage C, body / levers / lights**: the twin's key / levers / top light / EnterDoor handlers muted outside (they
  acted on the own car; EnterDoor = the same teleport), levers given back inside the twin where the manager holds the
  owner's lights / top / wipers (C / G "ltw", K / KG lights|top|wipers); the twin SHOWS the owner's lights (LI lines +
  a hook on ElectronicUpdate_All) (twin-ctl 18/18).
- Old relink / unbind / restyle code removed. Quick suite after stage C: all 18 PASS.
- **Stage D, screens / radio / horn / wipers** (NOTES "stage D"): the twin's screens work by themselves since the
  clean spawn (old fixScreens removed); the radio is a 4th "ltw" digit (inside the twin its button switches the
  owner's real radio, outside it is muted); the horn in the twin honks the owner's real car (HR), the owner's horn
  honks its twin on the other side (HN); the twin's wiper blades follow the owner's timeline (pose "WT").
  twin-ctl 24/24.
- **Stage E, radio music / gear lever** (NOTES "stage E"): no stations in the game - one playlist; in the other's
  twin the radio plays the owner's track (RT lines, a playlist trick: no call plays a given track), the twin's channel
  button skips the owner's real radio (RK); the own gear lever stood still with a twin around (GetGearboxActor
  answered the twin's lever) - fixed by a hook. twin-radio 9/9 (new, sound on), twin-ctl 26/26; quick suite: see the
  last NOTES entry.
- Radio / horn sound only checkable by ear in a real game.
- **After alpha 13** (NOTES "Radio in step, live loot, the cars colliding"; not in a zip yet): the radio in step
  (Wwise seek from C++ through the exe's AK::SoundEngine exports, the owner pre-picks the next track, the garage
  stereo follows the host), the player's own files by name (position unverified), live loot (container hooks, PUT
  requests), the cars collide and damage each other's parts. New tests garage-radio 10/10, loot-live 7/7, collide 6/6.
- **Alpha 14 built** (2026-10-27, `local/release/PacificDriveCoop-0.1.0-alpha14.zip`, install-test 10/10) with that.
- **After alpha 14** (NOTES "Alpha 14; the DJ in step, the cars' storages, the hit between the cars"; not in a zip):
  DJ breaks follow the owner (RI); the other's car's trunk and storage attachments are the owner's (carstore.lua:
  CS / CX / CN / CT; before, the twin's trunk WAS the local player's own trunk); a hit sends the shared speed (BI)
  instead of the kinematic twin's all-or-nothing. Tests twin-radio 13/13, car-store 12/12 (new, quick suite),
  collide 8/8. Owner deferred: the player's own radio files.
- **Alpha 15 built** (2026-10-27) with that. **After alpha 15** (NOTES "Alpha 15; the striker keeps going ..."; not
  zipped): a hit is symmetric (either side sees it, shared speed from both cars' velocities, BI both ways, the twin
  kicked onto the shared-speed line, 1 s hold); the car channel known after a player sync restart (hits were unseen on
  that side); storage changes numbered + acked (no stale refill) and per tile (puts / takes / moves on the same tile).
  collide 9/9 x4, car-store 16/16. Next (owner 2026-10-28): more realistic tests - see the plan in the chat / NOTES.
- **Alpha 16 built** (2026-10-28, `local/release/PacificDriveCoop-0.1.0-alpha16.zip`, install-test 10/10): the
  realistic-tests stage (NOTES "Tests closer to a real game"): soak-test.ps1 (bots both sides 20-40 min, state
  comparator compare-state.ps1, lossy link -Lag), and its fixes (perf 8-10 -> 4 ms, cache crash, kinematic jumps,
  drops from storages / knocked-off parts, exit door, kick walk anim). Seed 7: 40 min, 60/60 checks alike.
- **Anomaly sync done (after alpha 16, not zipped)** - NOTES "Anomaly sync": the nearer player's side runs a moving
  hazard (statesync HZ: HCLAIM / HGRANT / HDENY / HM / HREVOKE / HDEAD), the other's copy eases onto its pose.
  anomaly-test 9/9 (quick suite; the chase scripted: the save's supercharger mines stand locked even in a single
  game); hazard / interact / loot-live / revisit / contact PASS after. Also fixed: the guest's D for non-item actors
  (never applied), a native crash in CoopNative_Under (dead class pointer). Real grabbers checked: anomaly-test -Real (forest15.sav,
  Wilderness_Forest_15) 5/5, puppet led by velocity. Leeches not met yet. The damage stays the owner game's own.
- Was the plan (owner 2026-10-28: anomaly sync). Before it: hazard positions stream host -> guest ~1 Hz (M lines, guest copies
  physics off), mines go off through the host (X / BOOM). NOT done: targeting - each side's AI only knows its local
  player (GetPlayerCharacter / own car), host hazards ignore the guest; the guest's copies run their own AI and get
  teleported back to the host's pose each second. Plan: host picks the nearest of both players (the guest's puppet /
  twin car on the host), guest copies pure puppets with smoothed, faster pose stream, damage / latches to the guest as
  events; a two-instance test. Start by reading how each hazard finds its target (BP_Hazard_Leech: Should Go After
  Car, GetPlayerLoc; BP_HazardProperty_PlayerRange; check whether they already see the twin car via GetAllCarActors).
- Unrelated, deferred by the owner: shared loot pickups, gas station fuel, guest exit gate waiting for the host's
  documents, second arrival after a death.

## Alpha 12 (2026-10-26)
- **Alpha 12 built** (`local/release/PacificDriveCoop-0.1.0-alpha12.zip`, install-test 10/10, symbols in
  `local/release/symbols/0.1.0-alpha12`): point 3 as far as it goes without the rework - no driver seat in the
  other's car, entry through a free-seat door with the game's animation (tap; hold / taken seat = door only), the
  owner's real door opens and shows on the twin, side mirrors lit + the other car visible in the own mirrors, the
  seated puppet's legs inside the car (`M.legPose`), pose-cache fix, ExecuteWithDelay removed everywhere.
  Quick suite PASS (contact-test rewritten for the twin rules, 8/8). NOTES "Point 3" (end: "Finished for alpha 12").
- Owner still to test alpha 10/11/12 with the friend: ask for BOTH report zips; ask how the puppet's legs look.
- The twin rework followed (owner's decision; memory `twin-native-rework`): see "Latest" above.

## Where things stand (before point 3)
- **Alpha 0.1.0-alpha10** built: `local/release/PacificDriveCoop-0.1.0-alpha10.zip` (install-test 10/10). Not tested in a
  real game yet: the owner tests later with a friend - ask for BOTH players' report zips (Report.bat / F7 "Собрать
  отчёт"; hitches.log differs per side). Versions and what changed: `mod/release/CHANGELOG.txt` (Russian; add an entry
  before every build-alpha, check README.txt).
- Last quick suite (2026-10-26): all PASS except the known ghostseat lever flake (passes on rerun); f7 / esc / menu
  rerun PASS after the last menu fixes. Full suite (foot tests) not run since alpha 7 (on-foot mode is frozen).
- After alpha10 (2026-10-26): robustness round (NOTES "Robustness round"): hooks.lua, per-module cost in hitches.log
  F lines, host pass in C++ (state 4.4 -> 0.55 ms per frame), symbols per build + `tools/crash-stack.ps1`. Not in a
  zip yet - goes into alpha11.
- Real tests so far: alpha 4 (no connect), 6, 8 (one player), 9 (both players). Alpha 9's findings are fixed in alpha10
  (NOTES "Owner's real test of alpha 9", "The esc-test crash of this round").
- Test cases doc for the owner and friend (Claude Docs «CoopSync альфа: установка и тест-кейсы»,
  https://claude.ai/artifact/Hz1wWLEvnHgJFQiTmKSwCo): written for alpha 2-5, outdated (on-foot cases, CoopNet.exe).

## What the mod does (two players, each in its own car)
- Lobby: Steam friends-only lobby inside the game (`mod/CoopNative/net.cpp`, through the game's steam_api64.dll; the
  mod waits for the game's Steam). Menu: «Кооператив» in the pause menu (`menu.lua`: lobby, invite friends, leave) and
  the **F7 panel** (`panel.lua`: the same plus debug actions and "Собрать отчёт").
- Start flow: the lobby gathers in the garages (each sees the other's puppet; the guest's map table, time of day and
  weather are the host's); the guest's garage exit stays shut until the host leaves; driving out takes the guest to
  the host's zone (no junction pick), its car next to the host's; a run member that went home can come back.
- In the zone: the host's world list (spawns, loot, buildings' dressing) imported on the guest (~99 % of replicated
  classes, ~91-94 % of the whole zone) and cleaned up, hazards / mines / loot pickups via the host, players as puppets
  (interpolated), the other's car as a **twin** (a real car copy styled like the owner's, kinematic, driven by the
  stream; `twincar.lua`), weather / time of day from the host, next legs follow the host, going home rules.
- Everything travels in memory over the in-game network: lines (state + fast channels) and the host's documents
  (zone list, run descriptor, gates, map, session line; `link.lua` "doc:<name>"). Files only without it (relay tests).
- On-foot mode (guest riding in the host's car) exists but is frozen since alpha 7 (owner: cars only for now).

## Files
- Mod Lua `mod/CoopSync/Scripts/`: main, link (network / documents), hooks (every RegisterHook, safe), session (automation, gates, map sync), spawnsync
  (world list, import / cleanup jobs, native helpers), lootsync, statesync (host events, hazards), playersync (puppets,
  seats, cars, wheel), twincar, carghost (old ghost car, fallback), runsync (travel, insurance), mapsync, weathersync,
  menu, panel, hitch (hitches.log: G gaps, O ops, N job notes, F fps / mod ms per 10 s).
- Native half `mod/CoopNative/`: dllmain.cpp (Lua registration), net.cpp (Steam lobby + P2P, local test link,
  documents), world.cpp (class tags, Find / Under / TreePaths / ZoneCounts / OuterMap / ParentMap, HasPath, weak
  handles, TrackSet / TrackMoved / TrackNear). Built by `mod/native/build.bat` (build dir `local/native-build`) with UE4SS from source (`local/ue4ss-src`, commit 83330635);
  `UE4SS.pdb` there symbolizes crash dumps (cdb from Windows Kits\10\Debuggers\x64).
- Test-control mod `mod/CoopDev` (polls `local/instances/<tag>/coopdev/cmd.lua`). Tools `mod/tools/`:
  `run-all-tests.ps1 [-Quick|-Only a,b]` (16 quick tests incl. revisit, f7, esc, menu), `deploy.ps1` (Lua + DLLs),
  `start-zone.ps1`, `send.ps1`, `netlink.ps1` (tests' network: COOPSYNC_NET=tcp:<port>:<name>), `menu-shot.ps1`
  (screenshots of the menu), `steam-net-probe.ps1` (real Steam, one account), `build-alpha.ps1 -Version x`,
  `install-test.ps1`, `crash-stack.ps1 -Report <zip>` (dumps of a report with that build's symbols from
  `local/release/symbols/<version>`), probes in `tools/cmds/`.
- Release scripts `mod/release/` (install / uninstall / common, README, CHANGELOG); report `mod/CoopSync/tools/collect-report.ps1`.
- Old: `mod/net/CoopNet/` (C# helper, COOPSYNC_NET=exe fallback, not packed), `mod/net/relay.ps1` (relay tests).
- Test copy of the game `testgame/` (our UE4SS build; prebuilt originals in `local/ue4ss-prebuilt-backup`).
  Instances / userdirs `local/instances/`; owner's reports unpacked in `local/reports/`.

## Rules that bit before (also in memory)
- Never touch the real install / real saves: test copy + `-userdir`. One test run at a time. `-dx11` with graphics.
  Quick suite after changes. Ask before installs / downloads / accounts / publishing.
- UE4SS: `LoopInGameThreadWithDelay` ignores `return true` (use the `loop()` helpers); no UE4SS call inside Lua
  coroutines (jobs of steps: `Sync.runJob`); never keep Lua UObject objects across frames (paths or weak handles);
  in the frame a car's parts are spawned again touch nothing of that car, count frames not ms.
- UE4SS StaticFindObject on a missing path walks every object (~50 ms): use `SFO` (CoopNative_HasPath first).
- An error raised inside a UE4SS C++ call (failed RegisterHook, property of a bad object) degrades the Lua state even
  under pcall - repeated, the game crashes later somewhere in Lua: hook only through hooks.lua (CoopSyncHook), check
  before other risky calls, never let a loop repeat an erroring call. Crash rates need 8-run batches.
- Never key registries by object address (a new object can come at an old address: the own car taken for a twin);
  never trust paths across worlds (names come again on a second visit).
- PowerShell 5.1: scripts with Russian text need UTF-8 **with BOM**; Lua files **without** BOM; never name helpers
  like aliases (R, Sv, LS, Kill, $args).

## Known problems / risks (2026-10-26)
1. Unverified in a real game: alpha 8-10 network on two Steam accounts (P2P, NAT, latency), the in-memory documents,
   the second-visit fixes. The alpha 9 host showed ping 495 ms (during the 32 s freeze?) - real latency unknown; the
   puppet / twin stream assumes ~120 ms interpolation.
2. Frames still long: the arrival load (game, 12 s), the twin spawn (0.3 s), the import / cleanup spread over ~400 /
   ~80 frames (the guest plays meanwhile, the zone fills in during ~10 s); low fps under GPU load never measured here
   (headless) - the owner's F lines will tell.
3. Flaky tests: ghostseat lever (~1 in 3), drive (~1 in 4), esc / f7 key delivery (retries added).
4. Untested here: two Steam accounts, long sessions (hours), several legs in a row with cars, going home with loot in
   own-car mode at scale, death of a player in co-op.
5. UE4SS fragility: experimental build, Lua state degrades on C++ errors; the more logic moves to C++ the safer.
6. The owner's test-case doc is outdated.

## Next work (proposal, owner decides the order)
1. The owner's real test of alpha 10 -> fix from both report zips (hitches.log F lines = real fps / mod share).
2. Test gaps: a 2-hour soak (several legs, home, out again) with fps / mod ms checks; a death-in-co-op test; an
   update of the test-case doc for alpha 10.
3. Twin car of the other player: steering wheel / ignition / lights / screens as the owner drives (some done),
   collisions between the two cars.
4. Owner's list: radio sync (custom tracks), 3-4 players, on-foot mode back (riding in the host's car), ARC device
   as removable, paint.
5. Robustness: done in part (NOTES "Robustness round"); left: player sync ~2 ms per frame on the guest (twin pose,
   puppets), the guest's detection pass ~1.2 ms, single long import steps.
