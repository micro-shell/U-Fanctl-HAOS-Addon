import json
import time
from pathlib import Path

ROOT = Path('/sys/class/hwmon')

def read_sensors():
    results = []
    for folder in sorted(ROOT.glob('hwmon*')):
        try:
            name = (folder / 'name').read_text().strip()
            temperatures = []
            for file in sorted(folder.glob('temp*_input')):
                try:
                    value = float(file.read_text().strip()) / 1000
                    if 0 <= value <= 150:
                        temperatures.append({'channel': file.name, 'celsius': value})
                except (OSError, ValueError):
                    continue
            results.append({'sensor': name, 'temperatures': temperatures})
        except OSError:
            continue
    return results

options = Path('/data/options.json')
try:
    interval = int(json.loads(options.read_text()).get('interval', 30))
except (OSError, ValueError, TypeError):
    interval = 30
interval = max(10, min(300, interval))
print('U-Fanctl diagnostics only: no I2C access and no fan writes', flush=True)
while True:
    print(json.dumps({'hwmon': read_sensors()}, ensure_ascii=False), flush=True)
    time.sleep(interval)
