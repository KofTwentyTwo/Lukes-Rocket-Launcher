# Lukes-Rocket-Launcher

Level: Everything

Use `KofTwentyTwo/standards` on `main` at `~/.local/share/standards`. For a fresh copy, run `git clone --depth 1 --branch main git@git.kof22.com:KofTwentyTwo/standards.git ../kof-standards` in bash.
Read `CORE.md`, `practice/agents.md`, `code/README.md` and `practice/changes.md`. For the files you change, see `code/cpp.md`, `code/shell.md`, `practice/hardware.md`.

## Commands

Read `practice/hardware.md` before changing board or wiring information.

```bash
cd code/RocketLauncher && ./scripts/build.sh test
```

## Map

`code/RocketLauncher/` is the firmware project. `wiring/` and `prints/` cover physical assemblies.

## Traps

Use the host tests with all hardware disconnected. Never energize outputs as part of a software check.

## Differences

None.
