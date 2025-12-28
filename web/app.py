from flask import Flask, render_template, send_file                                                                                                                                                            # pyright: ignore[reportMissingImports]
import os

app = Flask(__name__)

LOG_FILE = "/app/system_log.txt"
REPORT_FILE = "/app/system_report.md"


def get_latest_values():
    cpu = ram = disk = load = "N/A"

    if os.path.exists(LOG_FILE):
        with open(LOG_FILE, "r") as f:
            lines = f.readlines()
            for line in reversed(lines):
                if "CPU:" in line and cpu == "N/A":
                    cpu = line.replace("CPU:", "").strip()
                elif "RAM:" in line and ram == "N/A":
                    ram = line.replace("RAM:", "").strip()
                elif "Disk:" in line and disk == "N/A":
                    disk = line.replace("Disk:", "").strip()
                elif "Load:" in line and load == "N/A":
                    load = line.replace("Load:", "").strip()
                if cpu != "N/A" and ram != "N/A" and disk != "N/A" and load != "N/A":
                    break

    return cpu, ram, disk, load


@app.route("/")
def index():
    cpu, ram, disk, load = get_latest_values()
    return render_template(
        "index.html",
        cpu=cpu,
        ram=ram,
        disk=disk,
        load=load
    )


@app.route("/report")
def report():
    if os.path.exists(REPORT_FILE):
        return send_file(REPORT_FILE)
    return "Report not found", 404


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
