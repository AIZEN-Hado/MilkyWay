#!/usr/bin/env python3
"""Installs the release APK on a running emulator, unlocks it and opens the demo shop."""
import re
import subprocess
import sys
import time

APP = "com.milkyway.milky_way"
PIN = "1234"


def adb(*args):
    done = subprocess.run(["adb", *args], capture_output=True, text=True, timeout=120)
    return done.stdout + done.stderr


def screen():
    adb("shell", "rm", "-f", "/sdcard/ui.xml")
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    return adb("shell", "cat", "/sdcard/ui.xml")


def wait(pattern, seconds=60, before=None):
    end = time.time() + seconds
    text = ""
    while time.time() < end:
        if before:
            before()
        text = screen()
        found = re.search(pattern, text)
        if found:
            print("Seen:", pattern)
            return text
        time.sleep(2)
    print("On screen:", re.findall(r'(?:text|content-desc)="([^"]+)"', text))
    log = adb("logcat", "-d").splitlines()
    print("\n".join([x for x in log if re.search(r"flutter|AndroidRuntime|Biometric|local_?auth|milky", x, re.I)][-150:]))
    sys.exit(f"Did not see {pattern}")


def tap(label):
    text = wait(label)
    node = next(n for n in re.findall(r"<node[^>]*>", text) if re.search(label, n))
    a, b, c, d = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node).groups())
    adb("shell", "input", "tap", str((a + c) // 2), str((b + d) // 2))


def enter_pin():
    # Until the shop shows, the phone's own PIN prompt has the focus.
    if "Set up my shop" not in screen():
        adb("shell", "input", "text", PIN)
        adb("shell", "input", "keyevent", "66")
        time.sleep(3)


def failures():
    lines = adb("logcat", "-d", "-s", "flutter").splitlines()
    return [x for x in lines if " flutter " in x]


result = adb("install", "-r", sys.argv[1])
print(result)
if "Success" not in result:
    sys.exit("Install failed")
# A common phone size; the default test device is tiny.
adb("shell", "wm", "size", "1080x2340")
adb("shell", "wm", "density", "420")
adb("shell", "locksettings", "set-pin", PIN)

# A lock that fails only sometimes still shuts a shopkeeper out: start cold often.
bad = 0
for attempt in range(8):
    adb("shell", "am", "force-stop", APP)
    adb("logcat", "-c")
    adb("shell", "am", "start", "-W", "-n", f"{APP}/.MainActivity")
    time.sleep(4 if attempt % 2 else 8)
    adb("shell", "input", "text", PIN)
    adb("shell", "input", "keyevent", "66")
    time.sleep(4)
    text = screen()
    ok = "Set up my shop" in text
    print("Cold start", attempt + 1, "ok" if ok else re.findall(r'(?:text|content-desc)="([^"]+)"', text))
    print("\n".join(failures()))
    if "Milky Way unlock failed" in "\n".join(failures()):
        bad += 1
if bad:
    sys.exit(f"Unlock failed on {bad} of 8 cold starts")

wait("Set up my shop", 60, enter_pin)
tap("Try a demo shop")
wait("Meadow Dairy")
tap("Records")
wait("Est. gross profit")
print("The app opens, unlocks with the phone PIN and reads its database.")
