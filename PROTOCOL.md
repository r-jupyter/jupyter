# Settings protocol

Version 1. The capability `r-jupyter.settings` of the
[frontend capabilities protocol](https://github.com/r-jupyter/hera/blob/main/PROTOCOL.md)
shares the settings of the
frontend's extensions with the kernel, so that what the user chooses once, in
the frontend, applies to the code of every notebook. The frontend is where
settings are kept, declared and validated.

## Which settings

Only those of the extensions that say so, with a field at the top of the schema
that declares them:

```json
{ "title": "Progress", "r-jupyter.settings": true, "properties": {} }
```

The others are never sent, and can't be changed: they may hold secrets, and a
kernel may run on another computer.

## From the frontend to the kernel

The capability has a field `settings`, by plugin, then by setting:

```json
{
  "r-jupyter.settings": {
    "protocols": [1],
    "settings": {
      "@r-jupyter/jupyterlab-progress:plugin": { "display": "cell" }
    }
  }
}
```

These are the effective settings: what the user chose, and the defaults for the
rest. A setting without either is absent. When one changes, however it does, the
frontend announces what it supports again, with an `update`.

An announcement repeats what it said before when something else changes, and a
page may not know of a change made in another. A kernel with several connections
should take as a change only what differs from what the same connection said
last.

## From the kernel to the frontend

The kernel opens a comm to the target `r-jupyter.settings` for each change, with
the data of `comm_open`:

```json
{
  "version": 1,
  "method": "set",
  "plugin": "@r-jupyter/jupyterlab-progress:plugin",
  "key": "display",
  "value": "statusbar"
}
```

- `set` changes the setting for good, as the user would. The schema of the
  extension must accept the value.
- `reset`, without a `value`, goes back to the default.

This changes what the user saved: a kernel does it only when code explicitly
asks for it, never because a variable or an option of the session changed.

The frontend closes the comm with its answer:

```json
{ "status": "ok" }
```

```json
{ "status": "error", "message": "..." }
```

or, for a version it doesn't speak,
`{ "status": "error", "reason": "unsupported-version", "versions": [1] }`. It
also shows errors to the user, since the kernel hears of them after the cell has
ended. When the setting changed, the kernel hears of its value through the
announcement, as for any change.

Every page connected to the kernel receives the request, and does the same
change. The kernel takes the first answer.

## Several extensions

An extension that has the code of this protocol covers the settings of every
extension that shares them, not only its own. When several have it, each
announces the same settings, which is no change for the kernel, and JupyterLab
gives a request to one of them, which can answer for all.
[jupyterlab-r-progress](https://github.com/r-jupyter/jupyterlab-r-progress) has
it, in `src/settings.ts`, which other extensions can copy.
