from flask import Flask, jsonify, request
import subprocess
import os
import threading

app = Flask(__name__)

def run_scan():
    subprocess.run(["/app/process.sh"], shell=True)

def get_stats():
    try:
        result = subprocess.run(["beet", "stats"], capture_output=True, text=True)
        lines = result.stdout.strip().split('\n')
        stats = {}
        for line in lines:
            if ':' in line:
                key, val = line.split(':', 1)
                stats[key.strip().lower().replace(' ', '_')] = val.strip()
        return stats
    except:
        return {}

@app.route('/health')
def health():
    return jsonify({"status": "ok"})

@app.route('/stats')
def stats():
    return jsonify(get_stats())

@app.route('/scan', methods=['POST'])
def scan():
    thread = threading.Thread(target=run_scan)
    thread.start()
    return jsonify({"status": "scan_started"})

@app.route('/artists')
def artists():
    try:
        result = subprocess.run(["beet", "list", "-f", "$albumartist"], capture_output=True, text=True)
        artists = list(set(result.stdout.strip().split('\n')))
        return jsonify({"artists": sorted(artists), "count": len(artists)})
    except:
        return jsonify({"artists": [], "count": 0})

@app.route('/recent')
def recent():
    try:
        result = subprocess.run(["beet", "list", "-f", "$artist - $title", "added:-7d.."], capture_output=True, text=True)
        tracks = result.stdout.strip().split('\n')[:20]
        return jsonify({"recent": tracks, "count": len(tracks)})
    except:
        return jsonify({"recent": [], "count": 0})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
