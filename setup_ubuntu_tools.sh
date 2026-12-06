#!/usr/bin/env bash
# Rulează pe ubuntu-tools, cu adaptorul NAT (NIC2) conectat.
set -e
source ~/csml-venv/bin/activate
pip install -r "$(dirname "$0")/requirements.txt"
mkdir -p ~/p29/data
python -c "import sklearn, river, scipy; print('sklearn', sklearn.__version__, '| river', river.__version__)"
echo "Gata. Pune fisierele Kyoto 2006+ (.txt zilnice sau .zip lunare) in ~/p29/data"
echo "Apoi: source ~/csml-venv/bin/activate && jupyter lab"
deactivate
