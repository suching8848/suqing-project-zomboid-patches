"""Reuse the 42.22 texture fix only when Moodles in Lua is active."""
from pathlib import Path
import hashlib,sys
old,out=map(Path,sys.argv[1:])
raw=old.read_bytes()
if hashlib.sha256(raw).hexdigest()!='0a13abb34bf3414425a4cf80b393c276f7373f5be575646aba179686b7cee5aa':
    raise SystemExit('Recheck the 1.0.1 MoodlesIn.lua input first')
guard = 'local sqMILMods = getActivatedMods()\nif not (sqMILMods:contains("moodlesinlua") or sqMILMods:contains("\\\\moodlesinlua")) then return end\n\n'
out.parent.mkdir(parents=True,exist_ok=True)
out.write_bytes(guard.encode('utf-8')+raw)
