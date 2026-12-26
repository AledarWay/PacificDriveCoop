# Vehicle interaction regression log, 2026-12-17

Two local game instances with separate test profiles. Each scenario runs alone.
Relay loss simulates retransmission. Both PCs, real controllers, save persistence
and perception of animation still need a live playtest.

## Reproduce

Run from the repository root with the test game installed and closed.
The runner deploys first. Archive all-summary.txt and the corresponding logs
in local/instances before rerunning a scenario.

```powershell
powershell -File mod/tools/run-all-tests.ps1 -Quick
powershell -File mod/tools/run-all-tests.ps1 -Only interact-lag,drive-lag,seats,exit-seated,leg-seated,owncar-host,ghostseat,twin-equip,twin-state,twin-ctl,twin-radio,collide,car-store,twin-outside,seat-measure,part-break,backseat,trunk,contact,cars,entry-spin,carswitch -Lag 75,25,1
powershell -File mod/tools/run-all-tests.ps1 -Only seats,leg-seated,carswitch -Lag 75,25,1
powershell -File mod/tools/run-all-tests.ps1 -Only wheel,gascap,paint,runover,anomaly,garage-radio,nextzone,garage-seat,carswitch -Lag 120,40,1
```

### Partner entry through the rear door

Use `-Only ghostseat,backseat,exit-seated` with and without `-Fps 15 -Lag 120,40,1`.
ghostseat samples the host's rear left door during entry, counts DR opens and verifies seat 3.
A snapshot 900 ms after an external E command could land after the door closed. Check the
logged duration and command order. The driver's door twitch on rear exit is a separate issue.

### Repair next to a parked car

Run `-Only twin-equip -Fps 15 -Lag 120,40,1`. The guest car must descend before measuring.
Compare three and four wheels during host part swaps, inventory removal/refit and 24 s idle.
Both peers must stay under 15 cm and 2 degrees. The host uses SwapEquipment to remove its own
rear left wheel and a slot transfer for refitting. Test actual drops between cars separately.

Use `-Only wheel-repeat` to extend twin-equip with eight WheelRL and four DoorsFR cycles on the host,
each followed by idle observation. Check the manager reference after every monitored call on both peers.
On 2026-12-26 the default run passed 107/107. Under lag watch for door and three-wheel idle outliers.

### Repeated handover

Run `-Only entry-repeat -Fps 15` with and without `-Lag 120,40,1`. Each run exercises 12 guest entries
through the host driver's door. On 2026-12-22 both runs peaked at 0.4 degrees and 2 cm. The deliberate
45 degree spin triggered the monitor. Keep the 2 degree / 20 cm limits. On 2026-12-26 two lagged runs dived
on round 12. With a 200 ms settle interval four lagged runs passed, at most 0.4 degrees and 3 cm.
Check accelerator response and repeat on two PCs before closing the rare dive.

## First-tap and handback results

Eight successive carswitch runs passed **150/150 each**. Four used the local
link, one used 75/25/1, two used 120/40/1 and one used 150/60/1. All 48 entries
after setup succeeded with one highlighted tap. Sixteen entries used the
automatic completion path. The bot may adjust its aim before pressing.
Hold and walk-away checks exercise input callbacks without the native action.

- The test follows two stable weak references, checks pawn attachment, manager,
  controller, context and simulation on each side, then verifies each controller
  recovers within a second after deliberate misdirection in both types of seat.
- Both players borrow, return and borrow again. Only one applies throttle at a
  time. Target travel must reach 300 cm and idle drift must stay within 150 cm.
  The host exits first while the guest continues driving the host's car.
- Checks include independent light switching, lamp counts, door angles, hinge
  callbacks, equipment, effects and part state. A returned driver door must
  remain within 10 cm of its root. The test detected a 78.6 cm displacement.
- On the second handback a probe injects different health changes before and
  after physics transfer. Both copies must show host 40 to 35 to 32 and
  guest 40 to 33 to 30. A weakened joint is stressed by physics. The test
  verifies breakage and recovery. No real high-speed impact is implied.

| Run | Result | Observations |
|---|---:|---|
| Final Quick | 47/48 | staybehind missed late guest travel once, then passed 7/7 twice |
| Final extended run with -Lag 120,40,1 | 8/8 | leg-seated 10, knock 3, anomaly 9, collide 9, staybehind 7, part-break 8, cars 39, carswitch 150 |
| Additional -Lag 150,60,1 | 150/150 | carswitch only |

The relay setting applies to tests using relay.ps1. staybehind uses the
separate network executable. Earlier intermittent failures in world cleanup,
collision damage and wreck dismantling remain worth watching.

Local evidence under local/tap150-* in run order: high1, quick, retry, net,
final, final-net, seven, eight. Check each all-summary.txt for the tests run.

## Two-PC checklist

1. Use the same build and distinct paint, trunk items, fuel levels and headlights.
   Record both views. First park close together, then repeat facing opposite ways.
2. Aim alternately at both cars, operate each door, swap a wheel, transfer a
   marked trunk item and refuel one car. Compare the untouched car on both PCs.
3. Exchange drivers twice. Alternate throttle, brakes, horn, lights, radio,
   wipers and gear. One exits while the other drives. Try a blocked rear seat,
   then free it. Check the exit side, control and doors after each return.
4. Repeat with an open door, on a slope and during a zone transition. Disconnect
   a borrower while stopped, reconnect and check physics, inventory and seats.
5. On failure capture both logs, wall time, car owner, driver, aimed object,
   last successful action and whether a second interaction restores control.

## 2026-12-18 - guest catches up

Final local NetLink series across 11 starting maps, all ending in Wilderness_Rocky_07.
15 staybehind runs passed 9/9 and 15 staybehind-silent runs passed 11/11.
The guest waits 45 seconds with only its own car, then drives through the gate.
Both variants require one exit, one follow, one load and both remote players and
cars restored. Nextzone passed 23/23 twice. Quick passed 47/49 with knock and
collide green on rerun. Cars passed 39/39 and carswitch 150/150 in final Quick.

## 2026-12-18 - high-speed exit

Four staybehind-fast (11/11) and four staybehind-fast-silent (13/13) passed.
The test uses overlap-only chassis responses to avoid scenery impacts and
measures at least 180 km/h on approach. Full collision and Steam need live QA.
One baseline miss had a trace gap. Do not call SetParkingBrakeActive or Wake
to launch the car (guest crash). One host launch also aborted before testing.
The sweep skips gaps above 300 ms and moves above 25 m to limit false exits.

## 2026-12-20 - abrupt link loss while parked

Cut the relay after the remote driver takes over. Wait 20 s for the 15 s
player timeout and the 3 s grace period for the native exit. The host can
identify two-car play from lastOtherRecv even without the client ownCar flag.
Use Sync.alive to exclude pending destruction. Check the original car by weak
handle, seat, controls, simulation, door alignment, callbacks and part state.
Before recovery 37/42 passed. Final mutual swaps passed 52/52 four times.
With 120 ms delay, 40 ms jitter and 1% loss the host-only and guest-only runs
passed 41/41 each, mutual 52/52. No Steam rejoin or trunk content test here.
