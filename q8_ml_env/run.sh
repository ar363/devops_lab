#!/usr/bin/env bash
# Q8: venv, install, execute the notebook, commit it, start JupyterLab on :8888
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

# ==================== TEARDOWN (not for record) ====================
[ -f server.pid ] && kill "$(cat server.pid)" 2>/dev/null || true

# ==================== SETUP (not for record) ====================
[ -d .git ] || git init -q -b main
git config user.name  >/dev/null || git config user.name "Student"
git config user.email >/dev/null || git config user.email "student@example.com"
printf 'venv/\n*.log\n*.pid\n.ipynb_checkpoints/\nremote.git/\n' > .gitignore
[ -d remote.git ] || git init -q --bare -b main remote.git
git remote get-url origin >/dev/null 2>&1 || git remote add origin "$PWD/remote.git"

# ******************** WRITE IN RECORD (as in lab manual) ***********
# FILES TO WRITE: requirements-ml.txt, and the two cells of ml_setup.ipynb
#   manual's versions: numpy==1.26.2 pandas==2.2.2 scikit-learn==1.3.2 jupyterlab==4.1.0
#
python3 -m venv venv
source venv/bin/activate
pip install -r requirements-ml.txt
pip freeze | grep -E "numpy|pandas|scikit-learn|jupyter"
jupyter nbconvert --to notebook --execute --inplace ml_setup.ipynb   # record: run the notebook
git add requirements-ml.txt ml_setup.ipynb
git diff --cached --quiet || git commit -m "Add ML environment requirements and verification notebook"
git push origin main

# ==================== SERVE (not for record) ====================
nohup venv/bin/jupyter lab --no-browser --ip=127.0.0.1 --port=8888 --ServerApp.port_retries=0 > server.log 2>&1 &
echo $! > server.pid
timeout 60 bash -c 'until grep -q "token=" server.log; do sleep 1; done'
echo "JupyterLab: $(grep -om1 'http://127.0.0.1:8888/lab?token=[a-f0-9]*' server.log)"
