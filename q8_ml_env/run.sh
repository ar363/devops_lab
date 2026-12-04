#!/usr/bin/env bash
# Q8: venv, install, execute the notebook, commit it, start JupyterLab on :8888
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
[ -f server.pid ] && kill "$(cat server.pid)" 2>/dev/null || true
[ -d venv ] || python3 -m venv venv
venv/bin/pip install -q -r requirements.txt
venv/bin/pip freeze | grep -iE '^(numpy|pandas|scikit-learn|jupyterlab)=='
venv/bin/jupyter nbconvert --to notebook --execute --inplace ml_setup.ipynb
[ -d .git ] || git init -q -b main
git config user.name  >/dev/null || git config user.name "Student"
git config user.email >/dev/null || git config user.email "student@example.com"
printf 'venv/\n*.log\n*.pid\n.ipynb_checkpoints/\n' > .gitignore
git add .gitignore requirements.txt ml_setup.ipynb
git diff --cached --quiet || git commit -m "Add ML environment requirements and verification notebook"
nohup venv/bin/jupyter lab --no-browser --ip=127.0.0.1 --port=8888 --ServerApp.port_retries=0 > server.log 2>&1 &
echo $! > server.pid
timeout 60 bash -c 'until grep -q "token=" server.log; do sleep 1; done'
echo "JupyterLab: $(grep -om1 'http://127.0.0.1:8888/lab?token=[a-f0-9]*' server.log)"
