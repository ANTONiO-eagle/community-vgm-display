#!/usr/bin/env python3
import hashlib
import json
from pathlib import Path
import sys


def describe(path):
    blob = Path(path).read_bytes()
    return {
        'bytes': len(blob),
        'pages_4096': (len(blob) + 4095) // 4096,
        'sha256': hashlib.sha256(blob).hexdigest(),
    }


base, candidate, fap = (Path(arg) for arg in sys.argv[1:])
a, b, package = describe(base), describe(candidate), describe(fap)
package.pop('pages_4096')  # FAP is stored on the SD card, not in the host image.
print(json.dumps({
    'base': a,
    'candidate': b,
    'delta_flash_bytes': b['bytes'] - a['bytes'],
    'delta_pages_4096': b['pages_4096'] - a['pages_4096'],
    'companion_fap': package,
}, indent=2))
