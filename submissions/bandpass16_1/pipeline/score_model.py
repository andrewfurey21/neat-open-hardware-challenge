#!/usr/bin/env python3
"""Score one data split and optionally compare simulated outputs bin by bin."""
import argparse
import json
from pathlib import Path

import numpy as np

from model import SESSIONS, integer_features, integer_product, read_block, score


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("data_dir", type=Path)
    parser.add_argument("session", choices=SESSIONS)
    parser.add_argument("--block", choices=("train", "val", "test"), default="val")
    parser.add_argument("--sim", type=Path)
    args = parser.parse_args()

    entry = Path(__file__).resolve().parents[1]
    spikes, velocity = read_block(args.data_dir, args.session, args.block)
    with np.load(entry / "models" / "compact_bank.npz") as weights:
        features = integer_features(spikes, weights[f"{args.session}_inputs"], weights["hidden"], weights["deep"])
        response = integer_product(features, weights[f"{args.session}_readout"])
    if args.sim:
        observed = np.loadtxt(args.sim, dtype=np.int64, usecols=(1, 2), ndmin=2)
        if len(observed) > len(response) or not np.array_equal(observed, response[:len(observed)]):
            raise SystemExit("RTL outputs differ from the fixed-point model.")
        print(f"BIT-EXACT: {len(observed):,} bins")

    manifest = json.loads((entry / "submission.json").read_text())
    affine = manifest["sessions"][args.session]["affine"]
    gains, offsets = np.array([affine["x"], affine["y"]]).T
    prediction = response * gains + offsets
    print(f"{args.session} {args.block} R² {score(prediction, velocity):.5f} over {len(spikes):,} bins")


if __name__ == "__main__":
    main()
