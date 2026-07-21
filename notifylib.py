NOTIFICATION_IDS = {
    "volumectl": 9993,
    "pylight": 9994,
    "toggle-touchpad": 9995,
    "screenshot": 9996,
    "toggle-colors": 9997,
    "wyspr": 9998,
}


def notify_send(
    app_name,
    message,
    value=None,
    hint=None,
    icon=None,
    timeout=2000,
    urgency="low",
    body=None,
):
    import subprocess
    
    if app_name not in NOTIFICATION_IDS:
        raise ValueError(f"Unknown app_name: {app_name}")
    
    cmd = [
        "notify-send",
        "-a", app_name,
        "-u", urgency,
        "-r", str(NOTIFICATION_IDS[app_name]),
    ]
    
    if hint:
        cmd.extend(["-h", hint])
    elif value is not None:
        cmd.extend(["-h", f"int:value:{value}"])
    
    if icon:
        cmd.extend(["-i", icon])
    
    cmd.extend(["-t", str(timeout)])
    cmd.append(message)
    if body:
        cmd.append(body)
    
    subprocess.run(cmd, check=False)


def play_sound(sound_id="audio-volume-change", description="changeVolume"):
    import subprocess
    subprocess.run(
        ["canberra-gtk-play", "-i", sound_id, "-d", description],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=False,
    )
