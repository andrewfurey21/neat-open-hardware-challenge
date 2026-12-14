#!/usr/bin/env bash
set -euo pipefail
ENTRY="$(cd "$(dirname "$0")/.." && pwd)"
PYTHON="${NEAT_PYTHON:-python3}"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
export ATEN_CPU_CAPABILITY=avx2 MKL_CBWR=AVX2 MKL_ENABLE_INSTRUCTIONS=AVX2
export ONEDNN_MAX_CPU_ISA=AVX2 OPENBLAS_CORETYPE=Haswell
export PYTHONDONTWRITEBYTECODE=1

case "${1:-}" in
    train)
        "$PYTHON" "$ENTRY/pipeline/train.py" "${2:?Provide the data directory}"
        ;;
    generate)
        "$PYTHON" "$ENTRY/pipeline/generate.py" "${2:?Provide the session name}"
        ;;
    all)
        "$0" train "${2:?Provide the data directory}"
        for session in indy_20160622_01 indy_20160630_01 indy_20170131_02; do
            "$0" generate "$session"
        done
        ;;
    *)
        echo "Usage $0 train DATA_DIR | generate SESSION | all DATA_DIR" >&2
        exit 2
        ;;
esac
