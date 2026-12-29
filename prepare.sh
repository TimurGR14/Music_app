#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
npm pack lamejs@1.2.1 --ignore-scripts --pack-destination "$tmp"
tar -xOzf "$tmp/lamejs-1.2.1.tgz" package/lame.min.js > app/src/main/assets/lame.min.js
cp "$tmp/lamejs-1.2.1.tgz" app/src/main/assets/lamejs-source.tgz
python3 - <<'PY'
from pathlib import Path
p = Path('app/src/main/assets/index.html')
s = p.read_text(encoding='utf-8')
for old, new in [
    ("if(!Number.isFinite(a.duration)||a.duration>180||a.duration/p[0]>240){tell('Лимит: 3 минуты исходника, 4 минуты результата');return}", "if(!Number.isFinite(a.duration)||a.duration<=0){tell('Не удалось определить длительность трека');return}"),
    ("if(b.duration>180||b.duration/p[0]>240)throw Error('трек слишком длинный');", ""),
]:
    if s.count(old) == 1:
        s = s.replace(old, new, 1)
    elif not new or s.count(new) != 1:
        if 'a.duration>180' in s or 'b.duration>180' in s:
            raise SystemExit('Unexpected audio duration checks')
p.write_text(s, encoding='utf-8')
PY
