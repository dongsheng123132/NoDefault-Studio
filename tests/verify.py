"""Recheck both theme routes in an isolated directory. No network or App required."""
import argparse
import json
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
skill = root/'skills/nd-studio'
tool = skill/'scripts/build.py'
schema = json.loads((root/'spec/theme.schema.json').read_bytes())
try:
    from jsonschema import Draft202012Validator
except ImportError:
    checker = None
else:
    Draft202012Validator.check_schema(schema)
    checker = Draft202012Validator(schema)

def encode(obj):
    return json.dumps(obj, ensure_ascii=False, separators=(',', ':')).encode()

def cases():
    v2 = dict(version=2, title='海上月光', plate='NoDefault', finish='navy', accent='silver',
              nightAccent='moon', motif='lunar', layout='standard', motion='still')
    v4 = dict(v2, version=4, title='青岚试装', finish='pine', accent='copper', motion='mechanical',
              composition='estuary', surface='foil', opening='rise')
    yield encode({k:v2[k] for k in schema['required']} | {'version':1}), True, True
    yield encode(dict(v2,version=3,clockTap='tubeTest',minuteGlow='ember',motif='twinGlow')), True, True
    for sample in sorted(skill.glob('*.ndstyle')):
        yield sample.read_bytes(), True, True
    for item in (v2,v4):
        data = encode(item)
        yield data, True, True
        yield encode(dict(reversed(list(item.items())))), True, True
        yield data[:-1], False, False
        yield data.ljust(2048), True, True
        yield data.ljust(2049), False, False
        yield b'{"version":2,' + data[1:], False, False
        yield b'{"tit\\u006ce":"X",' + data[1:], False, False
        for change in [dict(version=99),dict(version=True),dict(pro=True),dict(script='x'),
                       dict(url='https://example.invalid'),dict(title='茶'*25),dict(plate=' '),
                       dict(layout='script'),dict(motif='other')]:
            yield encode(dict(item,**change)), False, True
        for field in item:
            yield encode({k:v for k,v in item.items() if k!=field}), False, True
    for item in [dict(v2,finish='onyx'),dict(v4,layout='left'),dict(v4,version=2),
                 dict(v4,motif='twinGlow'),dict(v4,surface='gold'),dict(v4,clockTap='movement')]:
        yield encode(item), False, True
    for bad in [b'',b'\x00',b'https://example.invalid',b'NDP4',b'\xff',b'{}{}']:
        yield bad, False, False

def verify(tmp, swift):
    if swift:
        subprocess.run(['xcrun','swiftc',skill/'paper/Theme.swift',root/'tests/main.swift',
                        '-o',tmp/'parse'],check=True,timeout=90)
    total = 0
    for data,valid,structural in cases():
        total += 1
        src = tmp/'input.ndstyle'
        dest = tmp/(str(total)+'.ndpack')
        src.write_bytes(data)
        def run(*args):
            return subprocess.run(args,cwd=tmp,capture_output=True,timeout=15)
        result = run(sys.executable,'-B',tool,src,dest)
        if result.returncode != (0 if valid else 2) or dest.exists()!=valid:
            raise ValueError((total,result.stderr))
        if checker and structural and checker.is_valid(json.loads(data))!=valid:
            raise ValueError(('schema',total))
        if valid and (dest.read_bytes()!=data or run(sys.executable,'-B',tool,src,dest).returncode!=2):
            raise ValueError(('preservation',total))
        if swift:
            result = run(tmp/'parse',dest if valid else src)
            if result.returncode != (0 if valid else 1):
                raise ValueError(('Swift',total,result.stderr))
            if valid:
                src.write_bytes(result.stdout)
                if json.loads(result.stdout)!=json.loads(data) or run(sys.executable,'-B',tool,src,'--validate').returncode:
                    raise ValueError(('round trip',total))
    print(json.dumps(dict(ok=True,cases=total,swift=swift,schema=checker is not None)))

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--swift',action='store_true')
    with tempfile.TemporaryDirectory() as directory:
        verify(Path(directory), parser.parse_args().swift)
