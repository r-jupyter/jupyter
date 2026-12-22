# The logos of the r-jupyter features

A hexagon per feature, for this package and those it brings together, in the
style of [hera's peacock](https://github.com/r-jupyter/hera/tree/main/dev/logo):
its frame, its colours and its lettering. The eye of a peacock's feather is in
each of them, and what it does there says what the feature is: the handle of a
slider, the cells of a table, a feather that broke.

`feathers.py` draws them all, in `out/`. The names are outlines, in the Ubuntu
font (Ubuntu Font Licence), so that the files look the same everywhere. From
this directory:

```sh
pixi exec -c conda-forge --spec font-ttf-ubuntu --spec fonttools --spec python \
  python feathers.py
cp out/jupyter.svg ../../man/figures/logo.svg
pixi exec --spec librsvg \
  rsvg-convert -h 278 -o ../../man/figures/logo.png ../../man/figures/logo.svg
```

`out/progress.svg` is the logo of jupyter.progress, and so on: copy it to
`man/figures/` there, as above, and remove `out/`.

To add a feature, write a function that returns its drawing, named after the
feature, and add it to `FEATURES`. The drawing goes above the name, which starts
400 units down. Look at it 52 pixels wide too, as websites show it.
