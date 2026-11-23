---
name: arch-figures
description: Turn a model's code into publication-style architecture figures (TikZ). Finds the hierarchy and the shared building blocks, agrees a figure plan with the user, then draws overview-plus-block, lane, or spatial figures. Use when asked for an architecture diagram, model figure, block diagram, or paper figure of a network, layer, or pipeline. Not for data plots or quick Mermaid/Graphviz flowcharts.
---

# Architecture figures

Three stages. Do not draw before the user has agreed the plan.

## 1. Inventory (read the code, write no TikZ)

Read the constructors and `forward` paths; trust them over docstrings. Do not look for existing figures of the model. Produce:

**Hierarchy** — an indented tree, top module down to primitives (attention, MLP, norm, conv, pooling, search). Per node: its class or function, how many times it repeats, whether it is inherited from a parent model or added, and whether it is optional or off by default.

**Variants** — switches that change the structure, not just sizes: task modes, one-of-several sub-modules chosen at build time, a second pass that reuses the same blocks (encode once, decode many). A figure shows one variant; list them so the user can pick.

**Streams** — the tensors that persist (token sets, feature maps, latents, contexts, conditions): name, shape, where each is created and consumed.

**Exchanges** — every place one stream reads another (cross-attention, concatenation, gather/scatter, pooling, skip, conditioning of norms).

**Shared blocks** — every node that appears more than once: the same class in several parents, or the same pattern under different names. One row each: block, where used, what differs between uses, and whether the uses share weights or only the design. These are the candidates for a figure of their own.

Treat alternative implementations of the same arithmetic (fused kernels, backends, derivative re-implementations) as one node.

**Spatial mechanisms** — anything defined by positions (neighborhoods, sampling, frames, grids, trees).

## 2. Plan with the user

Show the inventory briefly (tree to three levels, the shared-blocks table, the variants; about 30 lines), then propose a figure plan and ask. Never settle the split alone.

A figure expands one node of the tree by one level. Candidate splits:

- a shared block gets one figure, and is a single named box everywhere else;
- a level with more than about a dozen boxes is split, or its sub-modules collapse to `group` boxes;
- streams that exchange information repeatedly get a lane figure;
- a spatial mechanism gets a spatial figure;
- a second pass or mode that reuses the blocks is a lane beside the first, not a second overview;
- parallel terms that are summed, multiplied or concatenated are drawn side by side into one combiner node.

Offer two or three plans of different size (for example: one overview; overview + the main block; the full set), each as a list of figures with one line on what it shows and what it hides. Then ask:

1. Who is it for, and where will it appear (paper, docs, talk)?
2. Which variant to draw (list the ones found), and is anything outside the main module in scope?
3. Which plan, or which figures to add, merge or drop?
4. Which blocks to open up, and which to leave as closed boxes?
5. What is the one thing each figure must make obvious?
6. Names and symbols to use for streams and blocks.

Wait for answers. If the user wants a change after seeing a figure, revise the plan first, then the figure.

## 3. Draw, one figure at a time

| The figure shows | Template |
|---|---|
| a module and one of its repeated blocks | `templates/overview_block.tex` |
| two or three streams exchanging information | `templates/lanes.tex` |
| a mechanism acting on positions | `templates/spatial_gen.py` |

Rules:

- **Text.** One to three words per box. No sentences: they go in the caption.
- **Shapes.** Small grey, beside the arrow or under the input; never in a box.
- **Roles.** `base` standard or inherited part, `hi` the point of this figure, `blk` the repeated unit, `side`/`feed` a secondary stream, `group` a closed sub-module. Same meaning in every figure of the set; a legend of at most three entries.
- **Same block, same look.** A shared block has one name, one colour and one symbol across the set.
- **Repeats.** Two, dots, one more; mark `×L`.
- **Callouts.** Orange numbers only for what the caption refers to.
- **Leave out** off-by-default options, dropout, casts, checks.
- **Spatial.** A generic shape; compute what is drawn from the drawn points.
- **Math.** At most one formula, and only if it is the point.

```bash
mkdir -p figs/src && cp <skill>/templates/* <skill>/scripts/render.sh figs/src/ && cd figs/src
./render.sh overview_block     # writes ../overview_block.pdf and .png
```

Open the PNG every time (copy it to a new name first, or a stale image may be shown). Fix every overlap. Show the figure, say what it leaves out, and ask before drawing the next.

Needs `latexmk`; the PNG step uses macOS `sips`.
