# Fixed bugs: symptom, cause, fix

One entry per fixed bug, newest first. Written for the next time something similar shows up: what it looked like,
what it really was, how it was found, what was changed. The engineering log with the whole story is NOTES.md; the
player-facing text is mod/release/CHANGELOG.txt.

Format:

```
## YYYY-MM-DD - short name
Symptom:   what the player / the test saw
Cause:     what was really going on
Found by:  how (probe, recording, test), so the method can be reused
Fix:       what changed (file:function)
Commit:    hash    Test: which test covers it now
```

---

## 2027-01-02 - Surplus building variants

When two seeds rolled different trailer sites, alignment counted extra guest frames without removing them. Prefer exact class matches and clean up unmatched frames with their children after completing the host set. Require matching world and complete frame counts.

## 2027-01-02 - Car sampling, radio controls and frame work

TD.onChannel rejected manual input for 2.5 seconds after any sync attempt. Guard only the automatic skip call. Check one new RK and a successful result on both radios. Sample owner and replica by a shared scheduled time and keep brake input active until both reads.

## 2027-01-02 - Tourist sway echo

A long swing could cross the two-second suppression deadline and send an extra TS. Check near the deadline and extend it by 450 ms while the body is still spinning.

## 2027-01-01 - Late weather assets

A preset missing on first lookup was cached as false forever. Resolve live weather objects on demand, throttling explicit reloads per path for five seconds.

## 2027-01-01 - Rear exit impulse

AttemptShut alone left an impulse for the next physics step. Finish immediately with the door blueprint SetDefaultDoorState. Keep the existing safety trace override and release pose filtering on success.

## 2027-01-01 - Rear exit door identity

Rear exit timers used paths that could resolve to replacement doors. Use weak handles for the doors and car, cancel stale timers on stop or a newer exit, and scope the angle override and outgoing pose filter to the original objects. Preventive fix from code review.

## 2027-01-01 - low FPS collision damage

At 15 FPS a receiver could move 56 cm in the same step as a 55 cm striker correction and take no damage. Account for shared travel up to 85 cm within the existing position cap. Limit extreme lateral velocity changes in the first 150 ms after a received push. Keep game damage and pre-impact slide.

## 2026-12-31 - contact crash during scratch reload

Reject reentrant and already pending guest loads. Contact now takes the normal direct garage route and verifies one map load. contact-legacy retains the original two loads. Restore the graphics and channel environment after launching the Esc test.

## 2026-12-31 - radio teaser synchronization

RequestInterstitial selected Ambient_Teaser on the guest. The DJ filter recognized only Ambient. Include both exact event names for owner broadcast and follower suppression, leaving unrelated dialogue alone.

## 2026-12-31 - fast F7 close and handback snapshots

F7 could close before the 250 ms widget setup, leaving the game paused. Track pause ownership immediately and invalidate delayed callbacks on reopen. Revisit deferred part snapshots once the four-second local edit window ends unless the part changed again.

## 2026-12-30 - wreck sockets and computer lights

Loot could reattach a wreck part before the damage watcher saw the actor disappear. Protect recently hit missing sockets immediately, including detached actors that remain valid. Reapply computer LED values after local electronics updates.

## 2026-12-30 - passenger fuel drain and fractional withdrawals

A passenger engine repeatedly sent Take Fuel deltas and kept the tank pending, blocking owner snapshots. Undo the manager debit without forwarding a second withdrawal for a passenger on that twin. Send fuel deltas with six decimal places. Long tests now compare effect paths as sets and honor requested network and FPS settings.

## 2026-12-30 - tank totals and late join status

The owner cap reported whole units while the twin summed fractional tank values. Replicating both cap and tank also generated redundant EY fuel messages. Exclude the derived cap from part state and read actual tanks on both co-op cars. Ten test scripts now retry a missing status file during replacement.

## 2026-12-30 - false guest exit on revisit

A transition event accepted a guest drifting outside the gate on Forest 15. Limit event padding to 300 ms of horizontal travel up to 5 m. Strict volume and swept checks are unchanged. Revisit tests the recorded scaled box and checks that the guest remains in play.

## 2026-12-29 - door replacement during a loan

Replacing the front right door with the same model left one hinge unprotected and copied old health to the replacement. Track each door instance by weak reference on the owner. Refresh hinge protection after fitting and again after actor initialization. Restore only matching instances. Filter delayed EY and EF by the generation sent in ES.

## 2026-12-29 - guest fuel reset before the next poll

An unchanged 30-second host refresh could erase a guest change before the
one-second poll. Tag repeats and protect local edits until sent plus a short
in-flight window. Reproduce in anchor-test with a same-frame barrel refresh.

## 2026-12-28 - parked handover impulse and replacement doors

Entry completion could bypass seating after a timeout. Check continuous readiness
and actual control transfer. Reject a narrow first-step parked launch (nose down,
tail up) once, before sending the pose. This mitigates a symptom, the original
force is still unidentified. Moving handovers are excluded.
A door refitted into an empty slot could stay absent from the pose cache. Refresh
that car and reseat only the replacement hinge on a kinematic twin. Scope wheel
and door health writes to their receiving car like equipment transfers. Check
motion against idle controls. One prior jolt occurred during idle.

## 2026-12-28 - independent trunk hinge on approach

The twin could start a second hinge simulation on a posed open lid merely by entering
the guest's interaction context. Keep it posed until a local action. The original low
lid was intermittent. Check runover heights (s simulated, k kinematic) and the two
closing sequences in cars. The runover test no longer reopens a dropped lid.

## 2026-12-27 - partner computer showed local status and time

The twin used the local UMG_ZoneTime tick and OverallText. Copy both readings from the
owner. The separate DC field works with older battery packets. cars-test marks the
guest screen, checks the host's two cars independently and restores the original values.
Status text follows the owner's language. Colors remain local.

## 2026-12-27 - late or shifted weather snapshots

Both missing cloud fields used the same Lua array index. North and world shifted left,
and even valid packets touched the sky before the world check. Keep both placeholders,
discard stale stamps and check the zone before touching the manager. The offline packet
test covers missing clouds and resuming in a new session. Keep checking fog at dawn.

## 2026-12-27 - excessive zone exit margin

A guest near an entrance could accept a distant transition event. InverseTransformLocation
returns local units. The event check now measures the excess along each axis in world cm.
Revisit exercises the real gate scales, including a tenfold scale on Y. A specific wait
after arrival prompted the investigation but could not be reproduced reliably.

## 2026-12-27 - guard guest inventory reads during import (suspected crash source)

Guest A7E4DF92 faulted in UE4SS IsA while wrapping a property value. InventoryContainer was
on the exception thread's stack in this dump and seven older ones. Lua pcall cannot catch
a native access violation. Both loot comparison and host transfers now use the same native
getter, checking the property representation, object array entry, class and ItemContainer
type before wrapping. The dump does not identify a Lua line. Keep tracking other signatures.

## 2026-12-26 - duplicate rear opening on partner entry

The guest sent DR 3 open twice, 82 ms apart in the archived run. The old single read caught
3:shut. A frame watch confirmed a physical opening plus two commands. TD.sendDoor now filters
repeat rear opens within 450 ms per door. Shut and toggle reset the filter. ghostseat checks
an initially shut door, multiple open samples, closure, one command and seat assignment.

## 2026-12-26 - Esc after losing solo pause

A forced late unpause after co-op stopped left a visible menu that Esc would not close.
session.keepRunning now tracks that widget by weak handle and restores pause if lost while
it stays visible. Closing it, losing the widget or resuming co-op ends the check. Test with
esc, esc-closed and esc-late. No new key hook.

## 2026-12-26 - short Tourist sway missed between polls

The guest body reached 140 deg/s in a controlled sample immediately after a quiet tick.
The host received no TS and measured 0 degrees. TOUR.tick now samples cached nearby bodies
each frame, skipping unmapped and quiet keys before reading physics. Proximity refresh stays
at one second. range checks remote tilt and that repeated reads cause no duplicates or echo.

## 2026-12-26 - wheel swaps jolted the other parked car

With all four guest wheels still installed, the guest suspension reacted to the host removing WheelRL.
Five of eight swaps exceeded two degrees and no idle controls did. twincar.fillCarSlot scopes NewCarActor
to the car receiving wheel or door changes, restoring the old reference even if fillSlot throws.
wheel-repeat checks both views, interleaved idle controls and manager identity. Keep door jitter under review.

## 2026-12-22 - refitted wheel lost before EX

Replaying the owner's prior EQ immediately after TransferSingleIntoSlot left both inventory and slot empty.
The EX watcher had not seen the change yet. In _applyEquip preserve a local transfer when EQ still matches
the old baseline. Leave the baseline unchanged for watchEquip. A missing part must be held by the player
to qualify. twin-put-on injects this ordering on both twins.

## 2026-12-23 - hazard drift after the last movement

After two seconds the host discarded the target. A 350 cm displacement then persisted until the next
movement. Keep the last pose while the peer owns the hazard, check drift once per second and resume easing
after correction. Clear on transfer, deletion and world change. Use HM sender time deltas for velocity.
anomaly tests both directions and death. anomaly-real compares paired positions after transfer.

## 2026-12-23 - active partner stayed hidden

A hidden actor in the same animation state stayed invisible indefinitely. Recheck actor and mesh visibility
for active partners even when the pose has not changed. Clear the attachment cache on respawn.
session-net hides a seated partner and checks actor visibility, mesh visibility and live connection.

## 2026-12-23 - foliage streamed after a break

The live lookup tolerated 60 cm, but pending breaks required an identical rounded key on setup.
A one-cell offset left a shrub standing. Wake the closest matching pending event and resolve the nearest
live instance of the same class. The test injects a 10 cm offset before setup.

## 2026-12-22 - rapid part changes invisible on the other car

The two-second EQ scan could miss a whole remove/refit cycle. Scan every 400 ms with the same
change detection and ten-second refresh. The peer saw all 24 changes in the lagged twin-equip run.
Two changes within one scan can still collapse into one snapshot.

## 2026-12-22 - extra guest exits after import

Creating two guest portals after import left five exits against three on the host even after two picks.
The initial import missed late rolls. The guest now sweeps unmapped exits after nine seconds of grace
only with a complete live host set in the active level. The storm manager's selected exit is protected.
Use portal-late to reproduce. Count live actors because destroyed ones may still report IsValid at (0,0).

## 2026-12-22 - contested anchor spent before host confirmation

At 900 ms a guest could consume the local item before rollback, which charged
both ARCs while the host kept the original. Hold the guest pickup out of
inventory until the host decides. Return the exact item on success. A repeated
request after a confirmed deposit must leave both inventories empty of that item.
Tests cover anchor-arc, anchor-throw and anchor-confirm.

## 2026-12-21 - one pedestal left both players holding an anchor

Real simultaneous holds produced two local hand items. Marking the pedestal
taken can also award the player merely aiming at it. Resolve ownership on
the host and remove only the losing pedestal's exact ItemInstance from the
hand or backpack. Quick now checks the next independent pickup as well.
This reconciles items still held when the decision arrives.

## 2026-12-21 - stale loot resources across sliced imports

The old positive cache returned an expired wrapper on same-path replacement.
Negative entries also hid assets loaded later. Cache weak handles, look up the
path on expiry, and discard pending fills and batch state at import start.
The offline loot-lifetime test failed on the previous code and passes now.
This fixes the cache defect. Attribution of historical crashes remains open.

## 2026-12-20 - both cars lost after a link cut during a swap

Missing DV release left owner simulation off and hinge callbacks muted.
The guest stayed attached to the replica. On player timeout release remote
control, exit locally, then dispose of the replica after the native exit.
An 8 cm hinge offset grew to 842 cm on re-entry. Realign the driver hinge
above 2 cm on lost-driver recovery. Normal handbacks retain 10 cm.
Tests cover borrow-host, borrow-guest and borrow-disconnect.

## 2026-12-18 - high-speed late exit

A 198 km/h pass can clear the 8.82 m trigger between two 500 ms polls.
Check the own car every frame with weak gate handles and clip short motion
segments against the local box. Recheck ownership and gate state before travel.
Tests passed four times each with normal and suppressed gate overlaps.

## 2026-12-18 - guest stranded after the host used the exit first

Symptom:   The guest drove through the exit but stayed in Wilderness_Forest_10 with exitmap=2/0/0.
Cause:     The early transition fired away from the guest. No second event or map appeared on entry.
Found by:  Quick and a repeatable staybehind-silent failure with gate collision disabled.
Fix:       Keep gate updates in the imported zone and sequence. After the host advances, check
           the seated guest's own car inside an active exit and use the normal pending follow.
Test:      nextzone 23/23, staybehind 9/9, staybehind-silent 11/11.

## 2026-12-17 - first tap and damage on return

- The native driver's door can open without attaching the player on the second
  exchange. TD.driverTapTick lets native entry finish first, then completes a
  short tap once after 800 ms if the same door, free seat, car context and
  nearby pawn still match. Holds and walking away cancel the fallback. Parked
  entry callbacks retain weak handles to the original car, door and component.
- A door was present and its callback restored, but the mesh was 78.6 cm from
  its hinge. It could not be highlighted. Checking IsBroken alone missed this.
  Twin.alignOwnerHinges checks displacement before enabling simulation and again
  when restoring callbacks. Only broken or displaced hinges are rebuilt.
- TD.stopDriving drains pending driver changes before DV releases the car.
  The final poll uses the driving role even if the manager already switched.
  carswitch verifies distinct last-tick damage on each car plus owner damage
  at handback. The hinge check uses a physical break on a weakened joint.

## 2026-12-16 - repeated car exchange

- A correct manager could mask a stale PlayerCarReference. Native.use checks the
  controller independently and avoids saving flags under an unexpected manager car.
  The guest's own-car lookup and seat device removal no longer fall through to the
  host replica when the guest car cannot be resolved.
- Driver doors disappeared on the owner's car during remote driving or handback.
  Twin.setDriven temporarily removes the door's self-bound constraint break handler
  during streamed motion. Weak handles restore it on the same part after 350 ms
  of settling or at teardown. Do not reseat all owner hinges on handback. In the
  experiment that destroyed multiple doors on both cars.
- Twin.watchState keeps unsent small changes while locally driving a borrowed car.
  The previous baseline advanced even when no delta went out.
- Regression coverage in carswitch includes wrong-controller injection and snapshots
  of the five door bindings before, during and after each exchange. See CAR-TESTS.md.

## 2026-12-16 - guest collision, wheel repair and revisit timing

- Guest received momentum but sometimes had no part damage. The old network tick could
  miss the physics contact. Sample the impulse every frame and account for closing speed
  when moving the remote car. If local physics already pushed the receiver, skip the
  extra contact step. 49b48e6, collide 9/9 in eight consecutive runs and Quick.
- The guest repaired a wheel to 175 and both sides then showed 60. A snapshot could land
  between the change and its poll. Watch changes before applying incoming ES so pending
  repairs survive until the owner responds. 49b48e6, twin-state 15/15.
- A 9921 ms arrival pause appeared after the second import in the test result. The gap
  preceded the import marker within the same second. Follow log order on the guest,
  require two imports and retain the original limit. 5d92d1b, revisit 11/11.

## 2026-12-15 - handback in Park, trunk bounce and mismatched light samples

- Returning a borrowed car released the owner's brake even in Park. TD.onDrive passes the
  owner's gear to Twin.setDriven, which respects Park when restoring simulation. cars now
  checks a stopped exit instead of driving into obstacles and jumping out while moving.
- The lid could hurt the guest on opening, then miss on closing during cooldown. Check the
  target angle in Twin.doorClosing and retain brief head contact on that mesh in TD.LID.
  runover checks both directions and the initial head position. Eight runs passed 10/10.
- nextzone compared rounded sun angles at different times. light-sample now measures the
  angular difference of paired directions. The original brightness and fog limits remain.
  weathersync corrects smaller time drift and sends twice as often.

## 2026-12-14 - stale junction events, lost braking and refuelling

- Revisit spent 31.9 ms per guest frame rebuilding objects from an earlier visit. Reset scans
  and roots, bind callbacks to a generation and filter numbered events by visit. d711391,
  revisit 11/11, guest 5.1 ms in the last Quick run.
- A passenger input stage cleared the remote brake after delivery. Write the received value
  to the controller as well. A tank snapshot could overwrite a transfer before polling.
  Record the delta when moving fuel. b547c4f, drive 24/24 and gascap 5/5.
- Delayed exit commands retained a car across travel. Resolve the weak reference again and
  compare with the current car. e0de911, startflow. The separate ProcessEvent dump remains open.
- The drop probe compared absent samples because the world item prefix hid the archetype.
  Strip the prefix and require positive maximum health. fb7a525, drop-state 5/5.

## 2026-12-12 - guest cancelled a covered exit or followed while staying behind

Symptom:   a waiting guest went back to playing in the previous zone after four seconds.
Cause:     the active gate test could fail under the cover. Ignoring it without checking the
           guest car at entry also allowed a remote departure to take a stationary guest along.
Found by:  nextzone trace at 15:43:01 and 15:43:05, then staybehind with exitmap=3/1/0.
Fix:       check the guest car near the exit before waiting. While covered, keep the overall
           five-minute timeout and skip the four-second cancellation.
Commit:    7bd2d6e    Test: nextzone 23/23, staybehind 7/7. The earlier UE4SS crash is unresolved.

## 2026-12-12 - Lua lint reported success when the compiler could not start

Symptom:   235 files reported OK despite repeated DLL relocation errors.
Cause:     PowerShell could leave LASTEXITCODE unchanged on a native launch error.
Found by:  running lua-lint.ps1 with luac54 blocked in the sandbox.
Fix:       catch launch errors and reject an empty compiler listing before checking globals.
Test:      the blocked run now exits 1 on audit.lua. The working compiler passes deployment.

## 2026-11-22 - the guest saw the junction map for a moment at the zone exit
Symptom:   at the zone's exit the guest's screen showed the junction map briefly before the loading cover. The design
           says the guest never sees the map (only the host picks), so the goal is no map at all, not a closed one.
Cause:     the map is opened by the game inside BP_ProgressionManager_C:Open Map UI. The mod's handler had been put in
           the SECOND hook position, which UE4SS does not call for these paths (the FIRST position's return counts, and
           for a Blueprint function the callback runs after the body). So the open was not answered inside its own call:
           the map survived until the next frame's guard (gateTick) closed it - one drawn frame. A pre-hook return can
           override a value, never skip a void body, so the map cannot be prevented from being built.
Found by:  the hook positions were made measurable, not guessed: both positions call the same handler and count which
           one fires (status hookpos=first/second); M.mapFlash (status flash=) counts the frames the guest's player menu
           was on screen while the mod wanted it closed, and hitches.log labels each close by where it came from
           ("hook first" / "tick"). nextzone-test asserts flash=0 AND no tick-labelled close.
Fix:       session.hookExits registers the same handler in both positions of Open Map UI and of
           BP_LevelTransition_EnterExit_C:DoLevelTransition (session.onMapOpen / onExitHook), so the close happens
           inside the game's own call, before the frame is drawn; gateTick stays as the backstop and counts the flash.
Commit:    d9a503a    Test: nextzone-test.ps1 steps 1 and 2 (flash=0 and no tick-labelled close). Measured run 2026-11-22:
           23/23, hookpos=3/0, every close labelled "hook first", no close from the tick.

## 2026-11-22 - the guest-only leech spawner bubble kept respawning anomalies
Symptom:   on the friend's two-PC test the guest had leeches latched on its car that the host never had; the stray
           sweep destroyed them, and they came back again and again.
Cause:     the guest generates the zone with its own RNG before importing the host's spawnlist, so its extra leech
           bubble survived the import cleanup: the bubble is a spawner, not a BP_Base_Hazard_C, and cleanup removed only
           BP_Hazard_MalfunctionMine_SuperCharger_C. Hazard sync is host->guest on mapped actors only, so the guest's
           extra hazards had no host key and the sweep removed them - while the bubble kept respawning them.
Found by:  the friend's reports (local/reports/friend-20261120, Forest_07): the guest's stray lines
           "BP_Hazard_Leech_Malfunction_C=1" at 22:30:40/43 and 22:33:35 against a host roll of 0/1.
Fix:       statesync STRAY.BASES gained BP_Hazard_SpawnBubble_Leech_Malfunction_C with a 30 s grace (longer, because the
           host's zone may have the same spawner mapped).
Commit:    4731151    Test: anomaly-test.ps1 (live check in a leech zone pending)

## 2026-11-22 - a part sawed off and dropped arrived intact on the other side
Symptom:   the guest sawed a broken headlight off and threw it on the ground; on the host the same item looked whole.
Cause:     a world item is created from its archetype alone (full health): the ES part-state lines cover only EQUIPPED
           slots, so an unequipped or dropped broken part had no health sync at all.
Found by:  the friend's two-PC reports (the guest's log named SM_CarPart_Headlight_Empty_01_L and its _Spare_01_World);
           lootsync.serItem / spawnWorldItem read only archetype + sub-containers + fuel.
Fix:       lootsync.worldState reads the actor's BP_HealthComponent (health, break health, ActiveEffects) and
           applyWorldState sets it back with the game's own setters. It rides as its own wire field - the client's DROP
           request (t[10]) and the 14th field of an S row - never inside the W| spec, because each side's health drifts
           from its own physics and an exact-string compare would never match.
Commit:    3650e05    Test: drop-state-test.ps1 (new, in the quick suite)

## 2026-11-21 - the guest was left behind in the old zone on the next-junction travel
Symptom:   going to the next junction, the guest reached the zone exit before the host; after a while it loaded back
           into the OLD zone while the host went on to the new one - they split. The guest had to drive out again and
           pick the junction itself to reunite.
Cause:     the host's zone save (4.5 MB) took ~23 s over Steam. While the guest waited at the exit in the OLD world for
           the host's NEW one, session.coverWanted's wrong-world lift (WRONG_WORLD_S=10) fired: "zone: at the exit" was
           not excluded, so the loading screen lifted, coverPause stopped pausing, the car rolled out of the exit volume
           and zoneExitTick cancelled followPending after 4 s outside - 1 s before the save arrived.
Found by:  the owner's two-PC friend test reports (local/reports/friend-20261120), timeline in channel/hitches.log:
           "not the host's zone ... screen lifted" at +10 s, "left the zone's exit (car out of the gate): playing on" at
           +14 s, the zone save document arriving at +23 s.
Fix:       session.coverWanted excludes "zone: at the exit" from the wrong-world lift (the mismatch is expected while
           waiting for the host's pick/save). The cover stays dark and the world paused, the car stays in the gate, the
           guest waits (SAVE_WAIT_S=90) and direct-loads the host's zone when the save arrives.
Commit:    646ad4d    Test: nextzone-test.ps1 21/21 (step 4: session._testWrongWorld forces the wrong-world window -
           at the exit the cover stays wanted, a playing guest in the wrong world still lifts)

## 2026-11-21 - the driver's door opened when leaving the own back seat by the in-car E
Symptom:   sitting in the own car's back seat and exiting by the in-car E, the driver's door swung open together with
           the back door (alpha22's fix did not hold live). Forcing the driver door shut instead faded the screen to
           black (the game's blocked-exit fade).
Cause:     the game hardcodes the front-left (driver) door for the in-car exit and opens it with a physics impulse.
           alpha22 held the door mesh's relative rotation, but a rotation write cannot stop a simulating body - physics
           won and the door rendered open. The ExitDoor-highlight test path exits out the back door directly and never
           opens the driver door, so backseat-test (19/19) missed the live in-car E path.
Found by:  the owner's live two-window test + a 25 ms door-mesh watch and an exit-call trace (exit-trace.lua). Failed
           variants recorded in NOTES: kinematic mesh breaks the constraint (the game destroys the door); physics
           velocity setters crash; AttemptShut alone black-screens; DoorTargetAngle=0 leaves the impulse twitch.
Fix:       playersync TD.backSeatExit holds the driver door shut with the game's OWN AttemptShut (10 ms) for the exit
           window and opens the back door; hookDoors registers a PRE-hook on BP_CarPart_Door_Base_C:GetFLDoorAngle that
           returns 90 for the own driver door during the window, so the exit safety trace clears (no black screen). The
           driver door still twitches ~8 deg from the impulse before AttemptShut brakes it - the safe floor (README
           Known issues). UE4SS: POST-only hooks (pre=nil) do not fire here; a pre-hook return overrides only the return
           value, not a void body.
Commit:    d16ba98    Test: backseat-test.ps1 23/23 (new in-car E section via Exit Car(false,false)); owner-confirmed live

## 2026-11-20 - the twin's red break-health bar stayed white in mechanic UI
Symptom:   the host sawed a door past white health into the red break bar; the guest saw only white on its twin,
           although the twin's health component already had health=0 and positive break health.
Cause:     GenericBar had the correct Current Instance, but its Blueprint also read the manager's single equipped-car
           state, i.e. the guest's own intact part. The twin's actual breaking state never reached that display path.
           UMG function hooks registered successfully but were never invoked by this widget (fixed=0).
Found by:  live UMG class enumeration, Current Instance vs GetInstanceBarAmount outputs, and real graphics captures.
           Synthetic SetHealth alone did not produce the native red event; the final test uses real Scrapper hits.
Fix:       playersync TD.mechanicUITick updates only twin items' HealthBar/BreakBar directly from Current Instance
           every 100 ms, including percent and red-bar visibility. Own-car native UI is deliberately left untouched.
Commit:    7baf7f4  Test: twin-state-test.ps1 15/15 (real damage); native/twin screenshots both show the red bar

## 2026-11-20 - the other car's cracked glass and flat tires were missing
Symptom:   the owner's door glass / installed tire broke locally, but the other player's twin showed neither the icon
           nor the gameplay visual; repairs had the same problem in reverse.
Cause:     ES carried numeric health and wear only. The game's item ActiveEffects sets (SE_Cracked_C, SE_FlatTire_C,
           and other status effects) were never authoritative on the twin.
Found by:  the owner's two-window test plus live ItemInstance.ActiveEffects / WorldActor comparisons on both cars.
Fix:       twincar serializes the sorted effect-class set in ES, applies/removes it through BP_StatusEffectManager_C;
           playersync EF returns repairs and changes from the side driving the twin. No material-specific workaround.
Commit:    0b2e415    Test: twin-state-test.ps1: 14 non-UI checks pass headless and graphics; both effects/repair directions

## 2026-11-20 - guest-only wheels survived a detach / harvest
Symptom:   a wheel removed and Scrapper-harvested on the host remained whole on the guest; interact repeatedly ended
           with two client-only Basic wheel world items after the guest's detach actions.
Cause:     the guest game created local world-item side effects that were not dropAsked and were never adopted by the
           host's S. The later D removed only the authoritative copy. The stray sweep also omitted Health world items.
Found by:  live mapping / pooled-host-item comparison with drained S/D queues, and interact's after-client diagnostics.
Fix:       statesync adoptWorld adopts only a same-class, exactly serialized unmapped item within 50 cm; DROP returns
           an authoritative S immediately. Health/Fuelable/anchor sweep classes added, dropAsked car parts protected.
Commit:    0b2e415    Test: interact-test.ps1 LOOT PASS, no client-only wheels; related world-item adoption in anchor-test

## 2026-11-20 - a thrown anchor stayed only on the thrower's side
Symptom:   the guest took and threw an anchor, but the host never got the dropped world object.
Cause:     anchors use BP_WorldManifestation_Anchor_C rather than BP_WorldItem_C. Sync.collect excluded it, so the
           inventory loss ended as drop_unmatched and no DROP request was sent, although Loot.serialize understood it.
Found by:  the live guest object returned matches=false, isItemActor/root=true and a valid W| serialization.
Fix:       spawnsync recognizes anchor world manifestations; the ordinary DROP/S/D pipeline replicates them. The guest
           DROP's immediate S also lets the predicted local anchor adopt its authoritative key at once.
Commit:    0b2e415    Test: anchor-test.ps1 14/14; throws both ways, adoption, inventory ownership, GRAB, ARC and fuel

## 2026-11-20 - the driver's door blinked when leaving the own back seat
Symptom:   leaving the host's own rear seat hid the driver's door briefly and could show it open afterwards, although
           the player used only the rear door.
Cause:     the game logically exits through the driver's door. TD.backSeatExit hid its mesh for 2.7 s, then restored
           whatever pose the hidden animation had reached; the open pose also went to the other side's twin.
Found by:  the owner's graphics report and new exit-watch samples of visibility/relative rotation every 30 ms.
Fix:       keep the mesh visible, hold only its relative rotation, leave physics/logical exit intact, and omit D1 from
           the outgoing pose during that window. A kinematic-mesh variant blocked exit and was reverted, not retained.
Commit:    0b2e415    Test: backseat-test.ps1 19/19; both roles, local/remote D1 angle 0, no hidden frame, rear exit works

## 2026-11-17 - the action audit crashed at startup and test processes stayed open
Symptom:   CoopSync died in construct_fname before "[CoopSync] loaded"; CrashReportClient and test games stayed until
           the user closed the report window by hand.
Cause:     audit.event called CoopSync.worldName before the first UWorld existed. start-zone also had no failure
           cleanup, and repeated launches accumulated copies with the same -userdir.
Found by:  the startup dump and A/B file groups; dofile/start after the fix and audit-test.
Fix:       audit reads only session S.world (assigned at a normal session tick), with no engine lookup at startup;
           CoopDev starts the audit for bots too. start-zone kills only the same tag's old processes and catches errors
           by closing the new process and CrashReportClient.
Commit:    346623f  Test: audit-test.ps1 (4/4, in the quick suite); real report ZIP contains audit.log/.1/.2.
           Note: crash-path cleanup has not been exercised by another deliberate crash; do not claim that separately.

## 2026-11-17 - the host's drop waited for full zone rescans
Symptom:   the host dropped an item and the guest saw it 1.8-3.2 s later; the target was 1 s.
Cause:     an inventory change forced three root scans and a serialization pass after each; the new item had no host
           event until that pipeline reached it.
Found by:  loot-live timings plus the hostLive / invScan / scanFrame path in statesync.
Fix:       statesync hostLiveDrop sends a new nearby world item directly now, +0.3 and +1 s; hostPathAdd puts its key
           into the pass cache so the next pre-scan pass cannot send D. The extra invScan rounds were removed.
Commit:    3d9f570    Test: loot-live 15/15 repeatedly and in the quick suite; host drop 405-427 ms

## 2026-11-17 - a second visit spawned runtime actors already loaded from the save
Symptom:   revisit applied bursts of S at 30-600 ms each; duplicate wreck spawns could end in a game crash.
Cause:     actors loaded from the host's zone save had new local paths and no host-key mapping; a runtime S spawned
           another copy. W| adoption also serialized every unmapped world item instead of only predicted drops.
Found by:  revisit's per-S adopt/spawn+loot hitch records; failed alternatives and two matching experimental dumps
           are documented in NOTES (normal Sync.deref replacement-at-path must be retained).
Fix:       statesync adoptExisting reuses the nearest unmapped same-class runtime actor within 50 cm, with an
           event-frame-only cache; adoptPredicted checks only actual dropAsked items.
Commit:    3d9f570    Test: revisit functional checks pass and the long duplicate S bursts are gone; its total < 8 ms
           budget remains open (players / session / arrival work included)

## 2026-11-16 - the test saves were rejected when Steam was not running
Symptom:   every reference-save load stopped after "CheckRootBlockDLC: Missing mounted DLC" and "SAVEFILE CONTAINS
           MISSING ENTITLEMENTS"; start-zone then spent four minutes waiting and continued in RB_MainMenu, making the
           quick suite's results meaningless.
Cause:     Steam was not running. The DLC pak was mounted, but PlatformIntegrationSteam failed SteamAPI_Init, so the
           game reported that the player did not own PDFeature_Fig and refused saves carrying its entitlement.
Found by:  the current and previous game logs compared: the working load had "Successfully initialized
           PlatformIntegrationSteam" and "Entitlement checks out ... PDFeature_Fig"; the failed one had neither.
Fix:       game-args.ps1 starts Steam when needed and waits for its ActiveProcess pid; start-zone.ps1 checks Steam
           initialization and the PDFeature_Fig entitlement before UserLoadGame and stops at once with a clear error.
Commit:    5e20e9e    Test: start-zone.ps1 after steam.exe -shutdown: Steam auto-started, the reference zone loaded

## 2026-11-15 - the other's car tipped nose down / jolted round at a hand-over to the driver
Symptom:   the guest takes the host's wheel: the host's car (both sides) thrown tail up ~1 m, nose down 20-34 degrees
           for a second (1 in 2 at one spot); with that held off, a sideways jolt (2.4 m/s, turning 255 deg/s) the
           moment the driver's door shut at the end of the entry.
Cause:     the twin's doors' hinges (PhysicsConstraint, door mesh - chassis). Kinematic, the twin's doors are put by
           the owner's pose stream (doorEase) and the mod's own eased shut (TD.onDoorCall), off the frames the hinges
           were made with; the first physics step of the chassis (Twin.setDriven) pulled the car onto its doors, and
           a door the mod still moved on the driven car pulled it every frame. Not a contact: no hit event at all.
Found by:  mod/tools/dive-probe.ps1 (per-frame physics of the twin, first-frame overlaps, observing hooks on the
           exit's and the chassis' hit events), after ruling out capsule, stale velocity, controller state, lever,
           world-dynamic objects, wheels, ground (NOTES 2026-11-15); the shut doors' constraints broken by hand: none.
           Reseating a hinge while the chassis simulates threw the car 8.6 m up - only on a kinematic one.
Fix:       twincar.reseatDoors (shut doors' hinges set again where they stand, the twin still kinematic, in
           setDriven on); doorEase and the eased shut skip a simulating twin (M.simulating: its doors the game's);
           playersync TD.entrySettled: the drive starts once the player is seated (PercentInCar) and no mod-driven
           door ease is still running (Twin.doorsSettled), 4 s at most; an open door simulating by the game is left
           to the game and does not block the hand-over.
Commit:    5e20e9e    Test: dive-probe.ps1 (8 entries, 0.6 deg at most), entry-spin-test.ps1 (5/5, in the quick suite)
Update:    2026-11-17 - a residual repeated-entry dive reproduced later (21-30 deg). Three new hypotheses were
           disproved and reverted; this entry is only a reduction, not a complete fix. See NOTES "Residual nose dive".

## 2026-11-15 - "the car turns on the spot as I get in" (owner's item j)
Symptom:   now and then a car turned round, jumped or tipped as a player got into a car; entry-spin-test (new) saw a
           car moved 2.75 m and turned 22.5 degrees in one frame, cars thrown at up to 28 m/s, one rolled 131 degrees.
Cause:     three things, each found by sampling both cars on both sides every frame around the entries:
           1. TD.clearOwnCar (the guest's car out of the host's twin, 30 s after a twin spawn) took centres under 4.5 m
              apart for "inside": a car parked beside the host's was moved and turned to the host's car's yaw;
           2. a hit (bumpTick) was read from any jump of the own car's speed within 9 m of the twin, even with the cars
              not closing and with the own car kinematic (the other player driving it) - the shared speed went to
              the other side's car;
           3. a player turned down at the other's wheel (ghostLeave): the manager went back to the own car at once and
              the game's exit finished on it - the player put at the own car's exit, in its body, throwing it about.
Found by:  entry-spin-test.ps1 (every way in, both sides, the series around the worst frame), probes of the drive
           hand-over, the context switch and the own car's speed (TD.spinWatch now notes any such turn: "spin:" in
           the hitch log, the report).
Fix:       runsync.clearOfTwin: inside = the centre within the twin's footprint (460 along, 200 across), the car keeps
           its own yaw; twincar.bumpTick: the cars closing by >= 150 cm/s, and never for an own car not simulated here;
           ghostLeave (native cars): the other's car stays the context through the game's exit, no detach / teleport
           of the mod's unless still attached 2.5 s on. The nose dive at a hand-over: the entry above.
Commit:    9fcaa3f    Test: entry-spin-test.ps1 (5 of 6), cars, collide

## 2026-11-15 - the guest's game crashed in a wreck's SetupMaterials after a join
Symptom:   the guest's game died 2-6 s after a join (startflow, nextzone, revisit: 4 of ~12 runs), an access violation
           in a game function called from Lua, "MaterialInstanceDynamic ... is not a valid parent" right before.
Cause:     every host VP line (a wreck's paint, all every 20 s) ran SetupMaterials / SetupTintOnVehicleAndParts on the
           guest's wreck again; after a join from the host's zone save the wrecks already carry the host's palettes,
           and doing it again made MIDs of their MIDs - the crash inside it (crumb.txt: "state ev VP").
Found by:  hitch.lua crumbs (the step's name written before it runs, for 30 s after a sync start).
Fix:       statesync CoopSyncPaint.handle: the same palettes and the dynamic materials there - nothing set up again
           (ap_VP_same); the parts' paint as before. No crash in the runs since (startflow, nextzone, revisit,
           part-break, paint).
Commit:    9fcaa3f    Test: paint-test.ps1, startflow-test.ps1, nextzone-test.ps1

## 2026-11-15 - the guest's car stood with its engine off after the one load
Symptom:   knock-test: the guest's car did not drive; a player who drove out of its garage arrived with the engine off.
Cause:     a zone save loads the car with the ignition off; the travel used to bring it running.
Fix:       zonesave: the ignition at the drive-out kept (wasIgn); running then, the engine started again after the load
           (M.engineBack, the game's ToggleIgnitionState(2)).
Commit:    9fcaa3f    Test: knock-test.ps1

## 2026-11-15 - tests: collide's striker curved past, trunk's sample count, cars' brakes
Symptom:   collide: the striker passed the twin by 280 or rode up on it (centres 70 apart in the plane); trunk: the
           host's lid "not watched long enough" at 9 fps; cars 8b: the car still rolling when the host got out.
Fix:       collide-probe: the striker turned to face the twin at the launch, the closest approach in 3D; trunk-test:
           > 40 samples; cars-test: the foot brake through the pedal stage too, up to 20 s to stop.
Commit:    9fcaa3f    Test: collide, trunk, cars

## 2026-11-14 - the guest's detection pass ran back to back; its drops reached the host late
Symptom:   revisit: the mod's state sync took 4.5-26 ms a frame on the guest; loot-live: the guest's dropped item
           reached the host 1.2-4.5 s late (limit 1 s), the step flaky for weeks.
Cause:     the guest's detection pass (every mapped actor, 2 ms a frame) started TICK_MS after the last one STARTED;
           ~1100 actors took ~2.5 s at 25 fps, so a new pass began the moment one ended - for good - and drops
           were only looked for at a pass's end.
Found by:  timing every sub-tick of the state loop (M.profile t_*), in the real session's Lua state (send -Session).
Fix:       the next pass TICK_MS after the last one ENDED; a change of the player's inventory looks for drops at
           once and 0.3 / 1 s on (not at the pass's end). Host: the roots' filtered list cached per root scan
           (rebuilt every pass, part of its 15 ms), a third root scan 0.8 s after its own drop. Guest state
           3.1-3.3 ms a frame now; the guest's drop on the host 375-747 ms. Still flaky: the host's drop on the
           guest, 391-1240 ms (1 of 3 runs over).
Commit:    a66c4b9    Test: loot-live-test.ps1, revisit-test.ps1

## 2026-11-14 - zone to zone: the guest generated the next zone, then loaded the host's over it
Symptom:   nextzone / staybehind: from the guest's zone exit to playing in the next zone 57-62 s - the game's travel
           generated the zone (~20 s), then the host's zone save was loaded over it.
Cause:     the one load (own save + the host's Map spliced in) was only done from the garage; a zone exit followed
           the host by the game's travel (Run.follow).
Found by:  the guest's timelines in nextzone / staybehind after the garage join was made one load.
Fix:       session.lua zoneExitTick: at the exit the guest waits for the host's zone save and its file, then
           Run.prepareLeg (the leg only, no car insurance mid-run) + ZoneSave.directStart(path, "zone"); the arrival
           is the garage's one-load arrival. Fallback: the old follow if the load fails or comes back to this zone.
           40-42 s now. Also weathersync: after the one load the host's random north pick gave the guest 180 off -
           the host's north is set as it is when RandomizeNorth leaves it off.
Commit:    c51a736    Test: nextzone-test.ps1, staybehind-test.ps1

## 2026-11-14 - slow guest join: two loads when the guest drove out early
Symptom:   owner's two-games test: the guest's load was slow. The game logs: the guest drove out 0.4 s before the
           host's zone save, travelled (4.3 s), generated the zone itself (~14 s), then loaded the host's save
           (9.5 s) - in startflow 56 s from the host's arrival to the guest playing, "LOAD V4 Map 2, FAILED 1".
Cause:     session.lua took the one load from the garage only when the host's session line already named its zone
           save AND its file had arrived; otherwise it fell back to the old travel at once. The host publishes the
           line with list=- on arrival (from before zone saves: the guest generated meanwhile), and the save's file
           comes a moment after the line.
Found by:  the report's game logs (LoadMap / SAVE V4 times on both sides), then startflow's "one load not started:
           no host zone save yet".
Fix:       the drive-out waits (under the cover, SAVE_WAIT_S 90 s at most) for the host's save and its file
           (ZoneSave.hostSaveReady), then the one load; the old travel stays the fallback. startflow: 29 s, one load.
Commit:    c51a736    Test: startflow-test.ps1

## 2026-11-14 - the guest arrived in the host's zone standing beside its car
Symptom:   startflow-test (2 of 2 runs): the guest drove out of its garage seated, joined, and stood by its car.
Cause:     the zone save load re-seats the player only if it sat at the wheel when the load began; on arrival the
           mod moves the car to the host's entrance (2 km here) first, and the player was off the seat by then.
Found by:  startflow's "seated=false" with "car moved 2058 m to the host's entrance" just before "zone save load".
Fix:       session.lua records at the garage exit whether the guest sat at the wheel (ZoneSave.droveOutSeated);
           zonesave.lua re-seats after the load if it sat then or sits now (M.seatedNow).
Commit:    f6975c7    Test: startflow-test.ps1

## 2026-11-14 - throttle written by the mod never reached the car (the pedals' own stage overwrote it)
Symptom:   with the reference saves every driving check moved 0: the other player's throttle arrived (in_applied
           counted) but the car stood; the host read throttle 0 with the client's steer 0.25 next to it.
Cause:     the car BP has a pedal stage of its own: raw axis (RawThrottle) -> ThrottleTarget / ThrottleCurrent ->
           UserThrottleInput -> the vehicle controller. Headless with -nosound it did not run, so writing the User*
           fields drove the car. With sound on (the tests' new default, as a real game) it runs every frame and
           rewrote UserThrottleInput from its own 0. The same in a real game: the mod's hold-off of the pedals for a
           back-seat player (ZERO every frame) lost to it too.
Found by:  throttle-probe.lua: User* written 1 -> controller 0, moved 0; the game's own AccelerateBrake(1) -> moved;
           User + Raw + Target + Current written -> controller 1.0, moved 2664 in 3 s.
Fix:       playersync.lua writeInput also writes RawThrottle / ThrottleTarget / ThrottleCurrent and BrakeTarget /
           BrakeCurrent; the tests' own throttle loops (cars, carswitch, owncar) the same.
Commit:    f6975c7    Test: drive-test.ps1, wheel-test.ps1, cars-test.ps1

## 2026-11-14 - back seat: the exit lit only when looking straight at the side
Symptom:   owner's two-games test: on a back seat the door highlight came up only looking right at the door.
Cause:     the exit's highlight boxes (UICollision_ExitHandle / 2, 62 long) were moved to the back door hinge to
           hinge (dx = -123): centred at X -65, while the back door's own box spans -72..8 - half the box stood past
           the door's back edge and the door's front half had none.
Found by:  live probes of the boxes' places / extents on a reference car (the door's Interactive box, the handles).
Fix:       playersync.lua TD.placeExit: for seats 3 / 4 the handles go to the door's middle (40 behind the hinge,
           TD.BACK_DOOR_MID); the exit's points keep the hinge-to-hinge move. Not verified by a look from inside (the
           seated camera does not follow the control rotation in a test) - owner to check.
Commit:    f6975c7    Test: backseat-test.ps1 (the way out by the back door)

## 2026-11-14 - tests: a zone save starts with the engine off, back doors aimed at their hinge
Symptom:   (tests only) driving checks with the engine off; the guest's back door never lit in backseat-test, and its
           driver's door got taken off.
Cause:     a zone save loads the car with the ignition off (a departure arrives with it running); the look probe aimed
           at the door actor - the hinge, the box's very edge - from an eye 60 too high (before the character landed);
           the test pressed the seat exit with the player already on foot (that takes the driver's door off).
Found by:  throttle-probe (ign=0), the highlight manager's CacheHits (the seat slots' boxes instead of the door's).
Fix:       start-zone.ps1 starts the engine; twin-parts-look.lua aims at a back door's middle and re-aims from the real
           camera after landing; backseat-test uses Out (exit only when seated); gascap-test sums the car's tanks
           (an internal one and BP_CarPart_FuelTank_Base_Backseat); knock-probe falls back to young pines / small oaks
           and kicks the one nearest the guest (its side swaps in only those near its player); loot-share picks doors
           near the player and loot-live only doors both sides have loaded (a zone's doors can all sit in an
           underground site 30 km off); drive / wheel get the client out first (a zone start seats it on a back
           seat); twin-ctl starts the guest's engine before its wipers; the driver's-seat measure (diagnostics) no
           longer takes a back seat for the wheel. Since the throttle goes through the pedals' stage: collide-test
           no longer holds the gas 5 s before its launch (the car drove ~1500 past the aim spot, beside the twin, the
           launch missed it); the tests' brakes set BrakeTarget / BrakeCurrent too (owncar's car never braked and was
           still moving at the comparison).
Commit:    f6975c7    Test: backseat, gascap, knock, loot-live, drive, wheel, twin-ctl, collide, owncar

## 2026-11-14 - a reloaded zone's wreck parts all counted as one
Symptom:   part-break-test on the reference zone save: the wreck's parts listed as one part "None", sawing showed on
           neither side, the abort "array index evaluated to null".
Cause:     a zone loaded from a save gives every LootableTemplatePart MySocket = None (all 674 in the zone, every
           wreck class); the game does not save it. The mod keys wreck parts by socket everywhere (loot list, WRK
           health, trunk states, DETACH), so all parts of a wreck collapsed to one key. Players hit it when they
           continue a run from a save.
Found by:  the reference saves (the tests used to start in a freshly generated zone); a probe of MySocket per class,
           then each part's distance to the wreck mesh's sockets (0.0 for every part).
Fix:       lootsync.lua M.sockOf: MySocket, or (None) the parent mesh's socket at the part's place, written back to
           MySocket; statesync/lootsync and the test probes read sockets through it.
Commit:    f6975c7    Test: part-break-test.ps1

## 2026-11-14 - back seat: the camera looked through the back of the car
Symptom:   owner's two-games test: on a back seat the player sat too far back, the camera in the rear of the car.
Cause:     playersync.lua BACK_X = -60 was a guess ("headless: nobody looked at it").
Found by:  the devices the back seats hold, probed in the Quick start car: battery X +12..-64, fuel tank +7..-92 -
           the back rest at about -64; the hips ~20 in front of it.
Fix:       BACK_X = -45 (tests' seat tables too). Needs the owner's look in a real game.
Commit:    f6975c7    Test: drive-test, seats-test, anim-test (seat places)

## 2026-11-14 - after a first sit on a back seat the driver's door seated the player at the back
Symptom:   owner: "the host can't get to the wheel, the driver's door sits him at the back, even on a seat with a
           fuel tank" - in both cars.
Cause:     playersync.lua measured the driver's seat from the player's first seated frame of a session and built all
           seats from it; a first sit on a back seat was taken for the driver's (-60,-45.8 measured).
Found by:  live in the owner's session: selfInfo driver_seat_measured=-60.0,-45.8; reproduced with the host (back
           left first -> -60; driver's door first -> 46.5).
Fix:       seats are constants (seatRel: 46.2,-45.8,-12.3 mirrored, BACK_X behind), the socket delta from
           TempSocket_Seat's class default 27,-46,-16; the measure stays for diagnostics only.
Commit:    f6975c7    Test: seat-measure-test.ps1 (back seat first, then the driver's door)

## 2026-11-14 - the guest's garage took the host's zone weather
Symptom:   owner: when the host loaded into the zone before the guest left the garage, the guest's garage got the
           host's run weather.
Cause:     weathersync.lua applied every W line whatever the two sides' worlds.
Found by:  reading weathersync after the owner's report.
Fix:       weathersync.lua garageApart: this side in a garage, the host's world (W field 19) not one -> skip and drop
           the override once.
Commit:    f6975c7    Test: -

## 2026-11-14 - the guest's car arrived inside the host's car
Symptom:   owner: loading into the zone, the guest's car spawned exactly inside the host's car, the two flew apart.
Cause:     not found (the report had no mod log of that start - see the log rotation entry). The gate check works
           on the saved positions; the host's real car can stand elsewhere.
Found by:  the owner's report; the root cause still open.
Fix:       safety net: playersync.lua TD.clearOwnCar (30 s after the twin spawns, the guest's own car within 4.5 m of
           the host's twin is moved beside it: runsync.lua M.clearOfTwin / M.moveCar).
Commit:    f6975c7    Test: -

## 2026-11-14 - the driven car's parts' damage differed after a crash
Symptom:   owner: driving the host's car as the guest and crashing, a panel was full red on the guest, white on the
           host.
Cause:     the host's game also crashed its copy (the twin there, kinematic) and its own values went back over the
           driver's; both sides were authoritative for the same part.
Found by:  reading twincar watchState / applyState after the report.
Fix:       twincar.lua M.drivenHere: the side whose player drives the twin (it simulates there) sends its state and
           does not take the owner's.
Commit:    f6975c7    Test: carswitch-test.ps1

## 2026-11-14 - the report had no mod log of a crashed game
Symptom:   the owner's report after a crash and restart: coopsync.log / hitches.log only of the new start.
Cause:     main.lua and hitch.lua opened their logs with "w" at every start.
Fix:       the logs rotate (.1, .2) before they are opened; collect-report.ps1 takes them.
Commit:    f6975c7    Test: -

## 2026-11-14 - tests: the player stood beside the car, the guest's zone was another map
Symptom:   the first suite on the reference saves: drive / wheel / cars failed "own character on seat 1", the
           client's car copy 35 km off.
Cause:     a zone save loads the player on foot (a departure seats it); the guest's zone save was another map, and
           sync-test imports the host's world over it (the old start had both in the story's first zone).
Fix:       start-zone.ps1 seats the player (CommandEnterCar) after a zone load; make-zone-saves.ps1 puts both roles'
           zones on the host's map; revisit-test pins the second trip's map; car-store / twin-state start from the
           Quick start car's contents (trunk emptied of the test's kinds, a fuel can fitted, the wheel compared
           with what it was).
Commit:    f6975c7    Test: the suite

## 2026-11-14 - test games had no hotbar, no Tab inventory, no scan / take-off prompts
Symptom:   in a graphics test window the HUD was cut down: only the door prompt, no inventory bar, Tab did nothing,
           no health bar on parts, empty inventory, empty fuel tank.
Cause:     tools/start-zone.ps1 starts a game with UserNewGame(slot, STORY) and calls TravelToGarage the moment the
           opening level (Narrative_Forest_OlympicOpening_Sentry_01) loads - the opening, where the game sets up the
           HUD, the starting tools and the tutorial hints, never ran. Not a "tutorial mode" flag: IsExpeditionTutorial
           Active was false all along; GiveBasicTools / InitializeInventoryHints / StartFirstTimeExpeditionsFlow
           called by hand did not bring the HUD back.
Found by:  live probes on a graphics pair; the owner's own "Quick start" in the same build gave the full HUD.
Fix:       reference saves made by hand with the game's own Quick start (local/advsave/quickstart-host.sav,
           quickstart-client.sav); start-zone.ps1 loads them (COOPTEST_QUICKSTART=1).
Commit:    f6975c7    Test: every test booted through start-zone.ps1

## 2026-11-14 - garage dialogue never advanced, no subtitles, quest not updated
Symptom:   in a test game the garage conversation after Quick start never started, the quest did not update.
Cause:     the test games ran with -nosound; the dialogue waits for its voice line to finish playing.
Found by:  the owner noticed it in a manual Quick start; same build with sound worked.
Fix:       tools/game-args.ps1: sound on by default (COOPTEST_SOUND=0 turns it off).
Commit:    f6975c7    Test: -

## 2026-11-14 - a part sawn off came back with a fresh random health on the side that sawed it
Symptom:   part-break-test step 3 "the part broke off" failed: the part was there again with new health.
Cause:     two channels: WRK (health, fast) and lootsync's template parts list (S events, slower). The side that
           broke the part off had it gone; the host had not broken its copy yet, its next S event still listed the
           part, and lootsync.applyDiff attached it again.
Found by:  part-break-test logs: the part reappeared only on the breaking side, never on the other.
Fix:       statesync.lua WRK.brokenHere (wreck address + socket, 20 s) set when a part hit on this side goes
           invalid; lootsync.lua applyDiff skips re-attaching such a socket (WRK.brokenLocally).
Commit:    056ed6e    Test: part-break-test.ps1

## 2026-11-13 - wreck parts kept each side's own random health
Symptom:   part-break-test "the wreck's parts have the host's health" failed now and then.
Cause:     the host's full list sweeps every LootableTemplatePart in the zone; lines for wrecks the guest had not
           imported yet came back "unmapped" from WRK.apply and were dropped for good (only "nopart" was retried).
Found by:  a DIAG block in part-break-test (WRK.missed, applied counts) when the check fails.
Fix:       statesync.lua WRK.apply queues "unmapped" lines into WRK.missed like "nopart".
Commit:    fc9bc38    Test: part-break-test.ps1

## 2026-11-13 - "can't get into the other's car a second time" (carswitch-test)
Symptom:   the second entry into the other player's car failed now and then.
Cause:     not the mod: (a) the test's ExitDoor press sometimes opened the door without letting the player go;
           (b) a physics bump at the test's own teleport knocked the driver's door off (EmptyDoor slot).
Found by:  -Keep runs and live probes of the door classes.
Fix:       carswitch-test.ps1: exit retried until out, ParkHome with physics off, a door check before entering.
Commit:    fc9bc38    Test: carswitch-test.ps1
