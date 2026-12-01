# 20. The directory cache adds a folder beside a deleted one, not inside it

`DOS_Drive_Cache::AddEntry` resolved a path through its own last component. When the host deleted a
folder the cache still held and the guest made it again, the new entry landed inside the copy the
cache still had of the deleted folder.

It resolves the parent now, as `HoldsFolderOf` and `TakeEntry` already did. Offered upstream as part
of [pull request 6929, "dos: five defects in ATTRIB, the local drive and its cache"](https://github.com/joncampbell123/dosbox-x/pull/6929).

## What was wrong

`AddEntry` called `FindDirInfo` with the whole path. A lookup of the path walks into the entry the
call is about to add, and after a host-side delete that entry is the stale folder: the new folder
became a child of itself, and the cache's copy of the folder grew a level.

## What the fix changes

The parent is resolved and the leaf appended to it, the shape the other two functions in the file
already use. The removed `if (isDir) save_dir = nullptr;` went with it: the lookup is given the
parent, so the saved directory is the parent either way.

## The figures

Unpatched is upstream `main-ai` at `1140f6e9b`. `bench/hostgone.sh` has the guest make `D:\X` with
its own calls, fill it, say it is waiting, wait while the host deletes it, make it again with 39h
and list it:

| Step | Unpatched | Patched |
| --- | --- | --- |
| the folder made again | `made\|rc=0` | `made\|rc=0` |
| the listing after it | `listed=2\|.,..` | `listed=2\|.,..` |
| `CD D:\X\X`, the name the stale entry holds | error 3 | error 3 |
| the cache, instrumented | `dirfound=1 org=X`; the folder grows to eight entries | the parent is found, and the entry does not land inside itself |

Source: `bench/hostgone.sh <unpatched> <patched>` for the first three rows, and the cache
instrumented as the card describes for the last.

The two builds answer a program alike, which is why the last row is the one that shows the defect:
it needs the cache instrumented to be seen, and no program reaches that state.

## What a program can notice

Nothing here: both the listing and a change of directory check the host again and answer from it.
The fix keeps the cache's state true for whatever reads it next.

## How to check it

```sh
bench/hostgone.sh <build without the fix> <build with the fix>
```

It exits 0 when the two agree and 1 when they differ. A run that cannot be trusted is exit 3, and
it says which step failed. Its own test (`bash bench/hostgone.test.sh`) plays the captured runs
without an emulator.

## What it needs

Nothing.

## What is left

The state a program would have to reach to see this is the one the card describes: a listing or a
change of directory that trusts the cache instead of the host. Neither does today.
