#!/usr/bin/env python3
"""Exploratory SLIC segmentation of leaf images from the original notebook."""

from __future__ import annotations

import argparse
from pathlib import Path

import matplotlib.pyplot as plt
from skimage import io
from skimage.color import label2rgb
from skimage.segmentation import mark_boundaries, slic


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("image", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--segments", type=int, default=50)
    parser.add_argument("--compactness", type=float, default=10.0)
    args = parser.parse_args()

    image = io.imread(args.image)
    labels = slic(
        image,
        n_segments=args.segments,
        compactness=args.compactness,
        start_label=1,
        channel_axis=-1 if image.ndim == 3 else None,
    )
    overlay = mark_boundaries(image, labels)
    average = label2rgb(labels, image, kind="avg", bg_label=0)

    args.output.parent.mkdir(parents=True, exist_ok=True)
    fig, axes = plt.subplots(1, 3, figsize=(15, 5))
    for axis, panel, title in zip(axes, (image, overlay, average), ("Original", "SLIC", "Region means")):
        axis.imshow(panel, cmap="gray" if panel.ndim == 2 else None)
        axis.set_title(title)
        axis.axis("off")
    fig.tight_layout()
    fig.savefig(args.output, dpi=300)


if __name__ == "__main__":
    main()

