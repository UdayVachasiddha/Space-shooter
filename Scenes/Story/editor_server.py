#!/usr/bin/env python3
"""
ECHO-ZERO Story Data Local Editor Server
Serves the HTML editor and provides endpoints to directly read and write story_data.gd.
"""

import os
import re
import json
import shutil
import webbrowser
from http.server import HTTPServer, SimpleHTTPRequestHandler
from datetime import datetime

PORT = 8765
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
STORY_DATA_PATH = os.path.join(BASE_DIR, "story_data.gd")
BACKUP_PATH = os.path.join(BASE_DIR, "story_data.gd.bak")

DEFAULT_EMOTIONS = {
    "CONFIDENT": "#38bdf8",
    "DETERMINED": "#34d399",
    "RESOLUTE": "#10b981",
    "PANICKED": "#fb923c",
    "DESPERATE": "#f87171",
    "SHOCKED": "#facc15",
    "HEARTBROKEN": "#c084fc",
    "GRIEF": "#a855f7",
    "TENDER": "#67e8f9",
    "CALCULATING": "#60a5fa",
    "THINKING": "#93c5fd",
    "ROAR": "#ef4444",
    "FLATLINE": "#94a3b8"
}

def parse_speakers(content):
    """Parses const SPEAKERS block into a dictionary."""
    speakers = {}
    speakers_match = re.search(r'const SPEAKERS\s*=\s*(\{[\s\S]*?\n\})', content)
    if not speakers_match:
        return speakers

    block = speakers_match.group(1)
    speaker_pattern = re.compile(r'"([A-Za-z0-9_]+)"\s*:\s*\{([^}]+)\}', re.MULTILINE)
    for m in speaker_pattern.finditer(block):
        key = m.group(1)
        body = m.group(2)
        name_m = re.search(r'"name"\s*:\s*"([^"]*)"', body)
        tag_m = re.search(r'"tag"\s*:\s*"([^"]*)"', body)
        pitch_m = re.search(r'"pitch"\s*:\s*([0-9.]+)', body)
        color_m = re.search(r'Color\s*\(\s*([0-9.]+)\s*,\s*([0-9.]+)\s*,\s*([0-9.]+)(?:\s*,\s*([0-9.]+))?\s*\)', body)
        portrait_m = re.search(r'preload\s*\(\s*"([^"]*)"\s*\)', body)

        r, g, b = (0.15, 0.88, 1.0)
        if color_m:
            r = float(color_m.group(1))
            g = float(color_m.group(2))
            b = float(color_m.group(3))
        hex_color = f"#{int(round(r * 255)):02x}{int(round(g * 255)):02x}{int(round(b * 255)):02x}"

        portrait_path = portrait_m.group(1) if portrait_m else ""
        speakers[key] = {
            "name": name_m.group(1) if name_m else key,
            "tag": tag_m.group(1) if tag_m else "",
            "color": hex_color,
            "pitch": float(pitch_m.group(1)) if pitch_m else 1.0,
            "portrait": portrait_path
        }
    return speakers

def parse_emotions(content):
    """Parses const EMOTIONS block if present, or returns default emotions."""
    emotions = dict(DEFAULT_EMOTIONS)
    emotions_match = re.search(r'const EMOTIONS\s*=\s*(\{[\s\S]*?\n\})', content)
    if not emotions_match:
        return emotions

    block = emotions_match.group(1)
    pattern = re.compile(r'"([A-Za-z0-9_]+)"\s*:\s*Color\s*\(\s*([0-9.]+)\s*,\s*([0-9.]+)\s*,\s*([0-9.]+)', re.MULTILINE)
    for m in pattern.finditer(block):
        k = m.group(1)
        r = float(m.group(2))
        g = float(m.group(3))
        b = float(m.group(4))
        hex_c = f"#{int(round(r * 255)):02x}{int(round(g * 255)):02x}{int(round(b * 255)):02x}"
        emotions[k] = hex_c
    return emotions

def parse_story_data():
    """Parses story_data.gd into JSON data including speakers, emotions, and chapters."""
    if not os.path.exists(STORY_DATA_PATH):
        return {"error": "story_data.gd not found"}

    with open(STORY_DATA_PATH, "r", encoding="utf-8") as f:
        content = f.read()

    speakers = parse_speakers(content)
    emotions = parse_emotions(content)

    # Extract CHAPTERS dictionary
    chapters_match = re.search(r'const CHAPTERS\s*=\s*(\{[\s\S]*\})', content)
    if not chapters_match:
        return {"error": "Could not locate const CHAPTERS in story_data.gd"}

    chapters_raw = chapters_match.group(1)
    # Quote integer keys: e.g. 1: { -> "1": {
    json_prep = re.sub(r'(\d+):', r'"\1":', chapters_raw)
    # Remove trailing commas before } or ]
    json_prep = re.sub(r',\s*([\}\]])', r'\1', json_prep)

    try:
        chapters_data = json.loads(json_prep)
    except Exception as e:
        return {"error": f"JSON parsing failed: {str(e)}"}

    return {
        "speakers": speakers,
        "emotions": emotions,
        "chapters": chapters_data,
        "raw": content
    }

def hex_to_gd_color(hex_str, default_str="Color(0.15, 0.88, 1.0)"):
    hex_c = hex_str.lstrip('#')
    if len(hex_c) == 6:
        r = round(int(hex_c[0:2], 16) / 255.0, 2)
        g = round(int(hex_c[2:4], 16) / 255.0, 2)
        b = round(int(hex_c[4:6], 16) / 255.0, 2)
        return f"Color({r}, {g}, {b})"
    return default_str

def serialize_to_gdscript(chapters_data, speakers_data=None, emotions_data=None):
    """Converts speakers, emotions, and chapters back to pristine GDScript syntax."""
    lines = [
        "extends Node",
        "",
        "# PROTOCOL: ECHO-ZERO Narrative Database",
        "# Character-driven, emotional sci-fi campaign with portraits and rich BBCode formatting.",
        "# All dialogues are placed in peaceful Pre-Flight Briefings (Intro) and Post-Mission Debriefings (Outro),",
        "# ensuring ZERO gameplay distraction while the player is flying, dodging, and shooting.",
        ""
    ]

    # SPEAKERS
    lines.append("const SPEAKERS = {")
    if speakers_data:
        spk_keys = list(speakers_data.keys())
        for i, k in enumerate(spk_keys):
            sp = speakers_data[k]
            comma = "," if i < len(spk_keys) - 1 else ""
            lines.append(f'\t"{k}": {{')
            name_esc = sp.get("name", k).replace('\\', '\\\\').replace('"', '\\"')
            tag_esc = sp.get("tag", "").replace('\\', '\\\\').replace('"', '\\"')
            lines.append(f'\t\t"name": "{name_esc}",')
            lines.append(f'\t\t"tag": "{tag_esc}",')
            lines.append(f'\t\t"color": {hex_to_gd_color(sp.get("color", "#26e0ff"))},')
            lines.append(f'\t\t"pitch": {float(sp.get("pitch", 1.0))},')
            portrait = sp.get("portrait", "")
            if portrait:
                lines.append(f'\t\t"portrait": preload("{portrait}")')
            else:
                lines.append('\t\t"portrait": null')
            lines.append(f'\t}}{comma}')
    lines.append("}")
    lines.append("")

    # EMOTIONS
    if emotions_data:
        lines.append("const EMOTIONS = {")
        emo_keys = list(emotions_data.keys())
        for i, k in enumerate(emo_keys):
            hex_c = emotions_data[k]
            comma = "," if i < len(emo_keys) - 1 else ""
            lines.append(f'\t"{k}": {hex_to_gd_color(hex_c)}{comma}')
        lines.append("}")
        lines.append("")

    # CHAPTERS
    lines.append("const CHAPTERS = {")
    sorted_keys = sorted(chapters_data.keys(), key=lambda x: int(x) if str(x).isdigit() else str(x))
    for i, ch_key in enumerate(sorted_keys):
        ch = chapters_data[ch_key]
        ch_comma = "," if i < len(sorted_keys) - 1 else ""
        lines.append(f"\t{ch_key}: {{")

        # Metadata
        meta_keys = ["title", "epoch", "subtitle", "objective", "target_score"]
        for mk in meta_keys:
            if mk in ch:
                val = ch[mk]
                if isinstance(val, (int, float)):
                    lines.append(f'\t\t"{mk}": {val},')
                elif isinstance(val, bool):
                    lines.append(f'\t\t"{mk}": {"true" if val else "false"},')
                else:
                    escaped_str = json.dumps(str(val), ensure_ascii=False)
                    lines.append(f'\t\t"{mk}": {escaped_str},')

        # Dialogue sections
        sec_keys = [k for k in ch.keys() if isinstance(ch[k], list)]
        for s_idx, sec_name in enumerate(sec_keys):
            sec_list = ch[sec_name]
            sec_comma = "," if s_idx < len(sec_keys) - 1 else ""
            lines.append(f'\t\t"{sec_name}": [')

            for l_idx, line in enumerate(sec_list):
                l_comma = "," if l_idx < len(sec_list) - 1 else ""
                speaker = line.get("speaker", "COLE")
                emotion = line.get("emotion", "DETERMINED")
                text_json = json.dumps(line.get("text", ""), ensure_ascii=False)
                shake_part = ' "shake": true,' if line.get("shake") else ''
                lines.append(f'\t\t\t{{"speaker": "{speaker}", "emotion": "{emotion}",{shake_part} "text": {text_json}}}{l_comma}')

            lines.append(f'\t\t]{sec_comma}')

        lines.append(f"\t}}{ch_comma}")

    lines.append("}\n")
    return "\n".join(lines)


class EditorRequestHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        # Serve from project root so ../../Graphics is accessible
        super().__init__(*args, directory=os.path.abspath(os.path.join(BASE_DIR, "..", "..")), **kwargs)

    def do_GET(self):
        if self.path == "/api/status":
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(json.dumps({"status": "running", "target_file": STORY_DATA_PATH}).encode("utf-8"))
            return

        if self.path == "/api/story_data":
            data = parse_story_data()
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(json.dumps(data, ensure_ascii=False).encode("utf-8"))
            return

        if self.path == "/api/simulation_mode":
            mode = 1
            config_file = os.path.join(BASE_DIR, "dialogue_debug_config.json")
            if os.path.exists(config_file):
                try:
                    with open(config_file, "r", encoding="utf-8") as f:
                        cfg = json.load(f)
                        mode = int(cfg.get("simulation_mode", 1))
                except Exception:
                    pass
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(json.dumps({"simulation_mode": mode}).encode("utf-8"))
            return

        if self.path in ("/", "/index.html"):
            # Redirect to story editor
            self.send_response(302)
            self.send_header("Location", "/Scenes/Story/story_editor.html")
            self.end_headers()
            return

        return super().do_GET()

    def do_OPTIONS(self):
        self.send_response(200)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def do_POST(self):
        if self.path == "/api/simulation_mode":
            content_length = int(self.headers.get("Content-Length", 0))
            body = self.rfile.read(content_length).decode("utf-8")
            mode = 1
            try:
                payload = json.loads(body)
                mode = int(payload.get("simulation_mode", 1))
            except Exception:
                pass
            config_file = os.path.join(BASE_DIR, "dialogue_debug_config.json")
            with open(config_file, "w", encoding="utf-8") as f:
                json.dump({"simulation_mode": mode}, f, indent=2)
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(json.dumps({"success": True, "simulation_mode": mode}).encode("utf-8"))
            return

        if self.path == "/api/save":
            content_length = int(self.headers.get("Content-Length", 0))
            body = self.rfile.read(content_length).decode("utf-8")
            try:
                payload = json.loads(body)
            except Exception as e:
                self.send_response(400)
                self.send_header("Content-Type", "application/json")
                self.end_headers()
                self.wfile.write(json.dumps({"error": f"Invalid JSON payload: {str(e)}"}).encode("utf-8"))
                return

            try:
                # If raw GDScript code was sent directly
                if "raw_code" in payload and payload["raw_code"].strip():
                    new_code = payload["raw_code"]
                elif "chapters" in payload:
                    new_code = serialize_to_gdscript(
                        payload["chapters"],
                        payload.get("speakers"),
                        payload.get("emotions")
                    )
                else:
                    raise ValueError("Payload missing 'chapters' or 'raw_code'")

                # Create backup
                if os.path.exists(STORY_DATA_PATH):
                    shutil.copy2(STORY_DATA_PATH, BACKUP_PATH)

                # Write to story_data.gd
                with open(STORY_DATA_PATH, "w", encoding="utf-8", newline="\n") as f:
                    f.write(new_code)

                timestamp = datetime.now().strftime("%H:%M:%S")
                size = os.path.getsize(STORY_DATA_PATH)

                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.send_header("Access-Control-Allow-Origin", "*")
                self.end_headers()
                self.wfile.write(json.dumps({
                    "success": True,
                    "timestamp": timestamp,
                    "file_size": size,
                    "message": f"Successfully updated story_data.gd ({size} bytes)"
                }).encode("utf-8"))

            except Exception as e:
                self.send_response(500)
                self.send_header("Content-Type", "application/json")
                self.send_header("Access-Control-Allow-Origin", "*")
                self.end_headers()
                self.wfile.write(json.dumps({"error": str(e)}).encode("utf-8"))
            return

        self.send_response(404)
        self.end_headers()


def run():
    server_address = ("", PORT)
    httpd = HTTPServer(server_address, EditorRequestHandler)
    url = f"http://localhost:{PORT}/Scenes/Story/story_editor.html"
    print("=" * 60)
    print("   ECHO-ZERO // STORY DATA WORKBENCH SERVER")
    print(f"   Target: {STORY_DATA_PATH}")
    print(f"   Editor URL: {url}")
    print("=" * 60)
    print("Opening browser...")
    try:
        webbrowser.open(url)
    except Exception:
        pass
    print("Server running. Press Ctrl+C to stop.")
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\nStopping server.")
        httpd.server_close()


if __name__ == "__main__":
    run()
