"""Exportación aislada. Desde la raíz, indicar una carpeta de salida vacía."""
from pathlib import Path
import os
import subprocess
import sys

out = Path(sys.argv[1]).resolve()
out.mkdir(exist_ok=True, parents=True)
source = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).parent
scene = Path('scenes/t035_probe.tscn')
project = Path('project.godot')
normal = 'run/main_scene="res://scenes/game.tscn"'
trial = 'run/main_scene="res://scenes/t035_probe.tscn"'
assert not scene.exists() and normal in project.read_text()
gd = (source / 'route.gd').read_text().replace('"', '\\"')
scene.write_text(f'''[gd_scene load_steps=3 format=3]
[ext_resource type="PackedScene" path="res://scenes/game.tscn" id="1_game"]
[sub_resource type="GDScript" id="Script"]
script/source = "{gd}"
[node name="Probe" type="Node"]
script = SubResource("Script")
[node name="Game" parent="." instance=ExtResource("1_game")]
''')
try:
    project.write_text(project.read_text().replace(normal, trial))
    subprocess.run([os.getenv('GODOT','godot'), '--headless', '--path', '.', '--export-release',
                    'Web', str(out / 'index.html')], check=True)
finally:
    project.write_text(project.read_text().replace(trial, normal))
    scene.unlink()
html = out / 'index.html'
s = html.read_text().replace('"canvasResizePolicy":2', '"canvasResizePolicy":0')
html.write_text(s.replace('<script src="index.js">','<script src="probe.js"></script><script src="index.js">'))
(out / 'probe.js').write_bytes((source / 'probe.js').read_bytes())
