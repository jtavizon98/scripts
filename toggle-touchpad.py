#!/usr/bin/env python3
import os
import re
import subprocess
import sys
import signal

PID_FILE = "/tmp/touchpad-grab.pid"


def detect_backend():
    if os.environ.get("WAYLAND_DISPLAY"):
        return "wayland"
    if os.environ.get("DISPLAY"):
        return "x11"
    return None


def get_touchpad_device_x11():
    result = subprocess.run(
        ["xinput", "list", "--name-only"],
        capture_output=True,
        text=True,
    )
    for line in result.stdout.strip().split("\n"):
        if "touchpad" in line.lower():
            return line
    return None


def get_status_x11(device):
    result = subprocess.run(
        ["xinput", "list-props", device],
        capture_output=True,
        text=True,
    )
    for line in result.stdout.split("\n"):
        if "Device Enabled" in line:
            match = re.search(r":\s*(\d+)", line)
            if match:
                return bool(int(match.group(1)))
    return None


def get_touchpad_device_wayland():
    import evdev
    for path in evdev.list_devices():
        try:
            dev = evdev.InputDevice(path)
            caps = dev.capabilities()
            if evdev.ecodes.EV_KEY in caps:
                keys = caps[evdev.ecodes.EV_KEY]
                if evdev.ecodes.BTN_TOUCH in keys or evdev.ecodes.BTN_LEFT in keys:
                    if "touchpad" in dev.name.lower():
                        return dev
        except Exception:
            continue
    return None


def is_grab_process_running():
    if os.path.exists(PID_FILE):
        try:
            with open(PID_FILE, "r") as f:
                pid = int(f.read().strip())
            os.kill(pid, 0)
            return True
        except (ValueError, ProcessLookupError, PermissionError):
            try:
                os.remove(PID_FILE)
            except OSError:
                pass
    return False


def stop_grab_process():
    if os.path.exists(PID_FILE):
        try:
            with open(PID_FILE, "r") as f:
                pid = int(f.read().strip())
            os.kill(pid, signal.SIGTERM)
            try:
                os.remove(PID_FILE)
            except OSError:
                pass
            return True
        except (ValueError, ProcessLookupError, PermissionError):
            try:
                os.remove(PID_FILE)
            except OSError:
                pass
    return False


def start_grab_process(device_path):
    pid = os.fork()
    if pid > 0:
        with open(PID_FILE, "w") as f:
            f.write(str(pid))
        return True
    
    import evdev
    os.setsid()
    dev = evdev.InputDevice(device_path)
    dev.grab()
    try:
        for _ in dev.read_loop():
            pass
    except OSError:
        pass
    finally:
        try:
            dev.ungrab()
        except Exception:
            pass
        try:
            os.remove(PID_FILE)
        except OSError:
            pass
    sys.exit(0)


def notify_touchpad(enabled):
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from notifylib import notify_send
    icon = "input-touchpad-on" if enabled else "input-touchpad-off"
    message = "Touchpad on" if enabled else "Touchpad off"
    notify_send("toggle-touchpad", message, icon=icon)


def notify_error(message):
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from notifylib import notify_send
    notify_send("toggle-touchpad", message, icon="dialog-error", urgency="critical")


def toggle_x11():
    device = get_touchpad_device_x11()
    if not device:
        notify_error("No touchpad device found")
        return 1
    
    status = get_status_x11(device)
    if status is None:
        notify_error(f"Could not get status for device: {device}")
        return 1
    
    if status:
        subprocess.run(["xinput", "disable", device], check=False)
        notify_touchpad(False)
    else:
        subprocess.run(["xinput", "enable", device], check=False)
        notify_touchpad(True)
    return 0


def toggle_wayland():
    try:
        import evdev
    except ImportError:
        notify_error("evdev not installed. Run: pip install evdev")
        return 1
    
    devices = list(evdev.list_devices())
    if not devices:
        notify_error("No input devices accessible. Add user to 'input' group: sudo usermod -aG input $USER")
        return 1
    
    device = get_touchpad_device_wayland()
    if not device:
        notify_error("No touchpad device found")
        return 1
    
    if is_grab_process_running():
        stop_grab_process()
        notify_touchpad(True)
    else:
        start_grab_process(device.path)
        notify_touchpad(False)
    return 0


def main():
    backend = detect_backend()
    if backend is None:
        notify_error("Could not detect display backend")
        return 1
    
    if backend == "x11":
        return toggle_x11()
    else:
        return toggle_wayland()


if __name__ == "__main__":
    exit(main())
