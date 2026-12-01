# 22. MoveEntry carries the sorted flag with the lists it moves

`DOS_Drive_Cache::MoveEntry` swaps a moved folder's `fileList` and `longNameList` into its new
entry but left `longNameListSorted` behind.

The flag describes the list, so it travels with it now. Offered upstream as part of
[pull request 6929, "dos: five defects in ATTRIB, the local drive and its cache"](https://github.com/joncampbell123/dosbox-x/pull/6929).

## What was wrong

The destination entry is made by `AddEntry` in the same call and starts with the flag saying the
list is ordered, which is true of the empty list it was born with. The two lists then arrive from
the moved folder, and a list that had lost its order arrived under a claim that it had not.

`CreateShortNameID` searches that list with `upper_bound` when the flag says ordered, so the search
can stop in the wrong place. `CreateAlias` is what clears the flag: an alias whose trailing dot was
removed lands after a greater one, which is how a host name like `AA.` reaching the guest as `AA`
can break the order.

## What the fix changes

One assignment, after the two swaps: the destination's flag takes the moved entry's. The
destination cannot hold children of its own at that moment, because `AddEntry` returns false as
soon as the name resolves, so there is nothing of its own to lose.

## The figures

Read, not run. Three sequences were tried on a build instrumented to report the flag going false:
`lfnren.sh`, `exact.sh`, and a guest read of a host folder holding `AA.`, `AA2` and `AB`. None
produced the event, so no sequence in reach sets the flag false and then moves the folder.

## What a program can notice

Nothing today: the state the fix corrects is not reached by any sequence found, and when it is
reached the flag only decides how one search looks for an alias.

## How to check it

By reading the two lines and the entry `AddEntry` makes. A run would need the event above, which
none of the three produced.

## What it needs

Nothing.

## What is left

A case. If one is ever found, it belongs in `bench/lfnren.sh` or a script beside it, with the
folder's listing before and after the move as the answer.
