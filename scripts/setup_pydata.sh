#!/usr/bin/env bash
# Python data env used by yazi previews (npy/npz/parquet/ipynb) and for
# learning numerical Python. Needs miniforge in ~/miniforge3.
set -euo pipefail
CONDA="$HOME/miniforge3/bin/conda"
"$CONDA" create -y -q -n pydata python=3.12 numpy pandas pyarrow rich
"$HOME/miniforge3/envs/pydata/bin/pip" install -q nbpreview
mkdir -p "$HOME/.local/bin"
ln -sf "$HOME/miniforge3/envs/pydata/bin/nbpreview" "$HOME/.local/bin/nbpreview"
echo "pydata env ready: conda activate pydata"
