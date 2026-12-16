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

| Run | Passed scenarios | Observations |
|---|---:|---|
| Final Quick | 47/48 | anomaly gap 157 after host takeover |
| 75 ms, 25 ms jitter, 1% retransmission | 20/22 | seats needed stock equipment, leg-seated had extra actors and loot. interact-lag and drive-lag use their own 75/30 settings |
| 75/25/1 repeat | 2/3 | seats 27/27 and carswitch 126/126. leg-seated still failed |
| 120 ms, 40 ms jitter, 1% retransmission | 9/9 | Includes anomaly 9/9 and current two-car nextzone 23/23 |

### What the checks establish

- **carswitch** scored 126/126 on all four runs above. Both players start in
  their own cars, exchange, return and exchange again. Own entry uses a bot
  command. Borrowed entry positions the pawn, aims and sends Interact, sometimes
  twice. This does not guarantee first-tap entry. Exit uses the ExitDoor prompt.
- The test follows two stable weak references, checks pawn attachment, manager,
  controller, context and simulation on each side, then verifies each controller
  recovers within a second after deliberate misdirection in both types of seat.
- Only one player drives at a time. The bot applies throttle to the controller's
  current car. At 120/40/1 the six target distances were 372, 411, 380, 396,
  381 and 396 cm. All six idle distances rounded to zero. Minimum travel is
  300 cm and maximum allowed drift is 150 cm. The test also checks the interval
  after just the host exits and the guest still drives the host car.
- Each player switches the borrowed headlights independently. Compare lamp counts,
  door poses (>20 degrees), five door parts per car, owner hinge callbacks,
  equipment slots, effects and seven numeric fields (tolerance 1). A kinematic
  door may be visibly open. Its simulation flag alone cannot tell.
- Other passing scenarios cover controls (31), radio (15), parts (13), wear
  and repairs (15), storage (18), trunk (9), rear seats (23), contact (12),
  collisions (9), entry stability (5) and the general cars scenario (39).
  Numbers in parentheses are assertions per scenario.

### Outstanding observations

Legacy guest travel with leg-seated uses a manual import. On repeat, 1,033
extra objects survived the initial cleanup and four remained after 20 seconds
(limit two). All 218 host loot records matched but guest-only loot failed the
check. Keep this separate from nextzone in the current two-car session.
The anomaly takeover failure is intermittent. A passing repeat does not fix it.
During remote driving and for 350 ms after handback the owner's door constraint
break callback is suspended. Check real impacts during that window. The tests
verify that handlers return, without deliberately destroying a door after exit.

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
