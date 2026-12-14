#!/usr/bin/env python3
"""Export one complete session image and the single shared RTL weight ROM."""
import argparse
import json
from pathlib import Path

import numpy as np

from model import SESSIONS


ENTRY = Path(__file__).resolve().parents[1]


def pack_signed(values, width):
    mask = (1 << width) - 1
    return sum((int(value) & mask) << (width * index) for index, value in enumerate(values))


def hidden_rom(hidden, name, address_bits):
    width = 4 * hidden.shape[1]
    lines = [
        f"module {name}(input wire [{address_bits - 1}:0] address, output reg [{width - 1}:0] weights);",
        "  always @* begin",
        "    case (address)",
    ]
    for index, row in enumerate(hidden):
        lines.append(f"      {address_bits}'d{index}: weights = {width}'h{pack_signed(row, 4):0{width // 4}x};")
    lines.extend([
        "      default: weights = 0;",
        "    endcase",
        "  end",
        "endmodule",
        "",
    ])
    return "\n".join(lines)


def write_session(entry, model_path, session):
    with np.load(model_path) as model:
        bank = model[f"{session}_inputs"]
        readout = model[f"{session}_readout"]
        gain = model[f"{session}_gain"].tolist()
        rom = hidden_rom(model["hidden"], "neat_hidden_row", 6)
        rom += "\n" + hidden_rom(model["deep"], "neat_deep_row", 6)

    directory = entry / "rtl" / "gen" / session
    directory.mkdir(parents=True, exist_ok=True)
    (directory / "neat_weights.vh").write_text(rom)

    image = []
    for group in range(2):
        for index, row in enumerate(bank):
            image.append(f"@{256 * group + index:04x} {pack_signed(row[8 * group:8 * group + 8], 4):08x}")
    for index, row in enumerate(readout):
        image.append(f"@{512 + index:04x} {pack_signed(row, 8):08x}")
    (directory / "neat_weights.hex").write_text("\n".join(image) + "\n")

    manifest_path = entry / "submission.json"
    manifest = json.loads(manifest_path.read_text())
    manifest["sessions"][session]["affine"] = {"x": [gain[0], 0.0], "y": [gain[1], 0.0]}
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("session", choices=SESSIONS)
    args = parser.parse_args()
    write_session(ENTRY, ENTRY / "models" / "compact_bank.npz", args.session)


if __name__ == "__main__":
    main()
